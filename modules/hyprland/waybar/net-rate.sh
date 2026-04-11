set -euo pipefail

state_root="${XDG_RUNTIME_DIR:-/run/user/$UID}"
state_file="$state_root/waybar-net-rate.state"
mkdir -p "$state_root"

iface=""
gw=""

while read -r line; do
  local_words=()
  [ -n "$line" ] || continue
  read -r -a local_words <<< "$line"
  idx=0
  while [ "$idx" -lt "${#local_words[@]}" ]; do
    case "${local_words[$idx]}" in
      dev)
        if [ "$((idx + 1))" -lt "${#local_words[@]}" ]; then
          iface="${local_words[$((idx + 1))]}"
        fi
        idx="$((idx + 2))"
        ;;
      via)
        if [ "$((idx + 1))" -lt "${#local_words[@]}" ]; then
          gw="${local_words[$((idx + 1))]}"
        fi
        idx="$((idx + 2))"
        ;;
      *)
        idx="$((idx + 1))"
        ;;
    esac
  done
  break
done < <(ip -o route show to default || true)

if [ -z "$iface" ] || [ ! -r "/sys/class/net/$iface/operstate" ] || [ "$(cat "/sys/class/net/$iface/operstate")" != "up" ]; then
  printf '{"text":"󰖪 down","tooltip":"No active default route","class":"disconnected"}\n'
  exit 0
fi

if [ -d "/sys/class/net/$iface/wireless" ]; then
  icon=""
  class="wireless"
else
  icon="󰈀"
  class="ethernet"
fi

rx_now="$(cat "/sys/class/net/$iface/statistics/rx_bytes")"
tx_now="$(cat "/sys/class/net/$iface/statistics/tx_bytes")"
now="$(date +%s)"

prev_iface=""
prev_time=""
prev_rx=""
prev_tx=""
if [ -r "$state_file" ]; then
  read -r prev_iface prev_time prev_rx prev_tx < "$state_file" || true
fi

printf '%s %s %s %s\n' "$iface" "$now" "$rx_now" "$tx_now" > "$state_file"

format_rate_detail() {
  local bytes out
  bytes="$1"
  [ "$bytes" -lt 0 ] && bytes=0
  out="$(numfmt --to=iec-i --format='%.1f' "$bytes")"
  out="${out/Ki/K}"
  out="${out/Mi/M}"
  out="${out/Gi/G}"
  out="${out/Ti/T}"
  printf '%s' "$out"
}

format_rate_compact() {
  local bytes scaled
  bytes="$1"
  [ "$bytes" -lt 0 ] && bytes=0

  if [ "$bytes" -ge 1073741824 ]; then
    awk -v b="$bytes" 'BEGIN {
      value = b / 1073741824;
      if (value >= 100) {
        printf "%.0fG", value;
      } else if (value >= 10) {
        printf "%.1fG", value;
      } else {
        printf "%.2fG", value;
      }
    }'
  elif [ "$bytes" -ge 1048576 ]; then
    scaled="$((bytes / 1048576))"
    awk -v b="$bytes" 'BEGIN {
      value = b / 1048576;
      if (value >= 100) {
        printf "%.0fM", value;
      } else if (value >= 10) {
        printf "%.1fM", value;
      } else {
        printf "%.2fM", value;
      }
    }'
  else
    scaled="$((bytes / 1024))"
    [ "$scaled" -gt 999 ] && scaled=999
    printf '%3dK' "$scaled"
  fi
}

down_rate="  0K"
up_rate="  0K"
down_rate_detail="0"
up_rate_detail="0"

if [ "$iface" = "$prev_iface" ] && [ -n "$prev_time" ] && [ "$now" -gt "$prev_time" ]; then
  interval="$((now - prev_time))"
  down_bytes="$(((rx_now - prev_rx) / interval))"
  up_bytes="$(((tx_now - prev_tx) / interval))"
  [ "$down_bytes" -lt 0 ] && down_bytes=0
  [ "$up_bytes" -lt 0 ] && up_bytes=0
  down_rate="$(format_rate_compact "$down_bytes")"
  up_rate="$(format_rate_compact "$up_bytes")"
  down_rate_detail="$(format_rate_detail "$down_bytes")"
  up_rate_detail="$(format_rate_detail "$up_bytes")"
fi

ipaddr=""
while read -r line; do
  local_words=()
  [ -n "$line" ] || continue
  read -r -a local_words <<< "$line"
  if [ "${#local_words[@]}" -ge 4 ]; then
    ipcidr="${local_words[3]}"
    ipaddr="${ipcidr%%/*}"
  fi
  break
done < <(ip -o -4 addr show dev "$iface" scope global || true)

tooltip="$iface"
if [ -n "$ipaddr" ]; then
  tooltip="$tooltip $ipaddr"
fi
if [ -n "$gw" ]; then
  tooltip="$tooltip via $gw"
fi
tooltip="$tooltip\n↓$down_rate_detail/s ↑$up_rate_detail/s"

printf '{"text":"%s ↓%s ↑%s","tooltip":"%s","class":"%s"}\n' \
  "$icon" \
  "$down_rate" \
  "$up_rate" \
  "$tooltip" \
  "$class"
