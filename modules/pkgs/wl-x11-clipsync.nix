{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      clipSyncScript = pkgs.writeText "wl-x11-clipsync.py" ''
        import hashlib
        import shutil
        import subprocess
        import sys
        import time

        POLL_INTERVAL_SECONDS = 0.3
        PRIMARY_MIME_TYPES = (
            "text/uri-list",
            "x-special/gnome-copied-files",
            "application/x-gnome-copied-files",
            "text/html",
        )
        TEXT_MIME_TYPES = (
            "text/plain;charset=utf-8",
            "text/plain",
            "UTF8_STRING",
            "STRING",
            "TEXT",
            "COMPOUND_TEXT",
        )


        def command_exists(name: str) -> bool:
            return shutil.which(name) is not None


        def run_command(args: list[str], input_data: bytes | None = None, timeout: float = 0.8):
            try:
                return subprocess.run(
                    args,
                    input=input_data,
                    capture_output=True,
                    timeout=timeout,
                    check=False,
                )
            except (OSError, subprocess.SubprocessError, TimeoutError):
                return None


        def decode_lines(data: bytes) -> list[str]:
            return [line for line in data.decode("utf-8", errors="replace").splitlines() if line]


        def is_text_mime(mime: str) -> bool:
            return mime.startswith("text/") or mime in TEXT_MIME_TYPES


        def normalize_payload(data: bytes, mime: str) -> bytes:
            if not is_text_mime(mime):
                return data

            return data.decode("utf-8", errors="replace").rstrip("\r\n\0").encode(
                "utf-8",
                errors="replace",
            )


        def select_mime(targets: list[str]) -> str | None:
            unique_targets: list[str] = []
            for target in targets:
                if target not in unique_targets:
                    unique_targets.append(target)

            for mime in PRIMARY_MIME_TYPES:
                if mime in unique_targets:
                    return mime

            for mime in unique_targets:
                if mime.startswith("image/"):
                    return mime

            for mime in TEXT_MIME_TYPES:
                if mime in unique_targets:
                    return mime

            return unique_targets[0] if unique_targets else None


        def signature(mime: str, data: bytes) -> str:
            return hashlib.sha256(mime.encode("utf-8") + b"\0" + data).hexdigest()


        def read_wayland_clipboard():
            targets_result = run_command(["wl-paste", "-l"], timeout=0.5)
            if targets_result is None or targets_result.returncode != 0:
                return None

            mime = select_mime(decode_lines(targets_result.stdout))
            if mime is None:
                return None

            data_result = run_command(["wl-paste", "-t", mime], timeout=0.8)
            if data_result is None or data_result.returncode != 0:
                return None

            data = normalize_payload(data_result.stdout, mime)
            if not data:
                return None

            return {
                "side": "Wayland",
                "mime": mime,
                "data": data,
                "sig": signature(mime, data),
            }


        def read_x11_clipboard():
            targets_result = run_command(
                ["xclip", "-selection", "clipboard", "-o", "-t", "TARGETS"],
                timeout=0.5,
            )
            if targets_result is None or targets_result.returncode != 0:
                return None

            mime = select_mime(decode_lines(targets_result.stdout))
            if mime is None:
                return None

            data_result = run_command(
                ["xclip", "-selection", "clipboard", "-o", "-t", mime],
                timeout=0.8,
            )
            if data_result is None or data_result.returncode != 0:
                return None

            data = normalize_payload(data_result.stdout, mime)
            if not data:
                return None

            return {
                "side": "X11",
                "mime": mime,
                "data": data,
                "sig": signature(mime, data),
            }


        def write_wayland_clipboard(item) -> bool:
            mime = "text/plain;charset=utf-8" if is_text_mime(item["mime"]) else item["mime"]
            result = run_command(["wl-copy", "-t", mime], input_data=item["data"], timeout=1.2)
            return result is not None and result.returncode == 0


        def write_x11_clipboard(item) -> bool:
            result = run_command(
                ["xclip", "-selection", "clipboard", "-in", "-t", item["mime"]],
                input_data=item["data"],
                timeout=1.2,
            )
            return result is not None and result.returncode == 0


        def log(message: str):
            print(message, flush=True)


        def main() -> int:
            missing = [name for name in ("wl-copy", "wl-paste", "xclip") if not command_exists(name)]
            if missing:
                log(f"Missing clipboard helpers: {', '.join(missing)}")
                return 1

            last_wayland_sig = None
            last_x11_sig = None
            mirrored_to_wayland_sig = None
            mirrored_to_x11_sig = None

            wayland_item = read_wayland_clipboard()
            x11_item = read_x11_clipboard()

            if wayland_item and not x11_item and write_x11_clipboard(wayland_item):
                log(f"[startup] Wayland -> X11 ({wayland_item['mime']})")
                mirrored_to_x11_sig = wayland_item["sig"]
                x11_item = wayland_item
            elif x11_item and not wayland_item and write_wayland_clipboard(x11_item):
                log(f"[startup] X11 -> Wayland ({x11_item['mime']})")
                mirrored_to_wayland_sig = x11_item["sig"]
                wayland_item = x11_item

            last_wayland_sig = wayland_item["sig"] if wayland_item else None
            last_x11_sig = x11_item["sig"] if x11_item else None

            while True:
                time.sleep(POLL_INTERVAL_SECONDS)

                wayland_item = read_wayland_clipboard()
                x11_item = read_x11_clipboard()

                current_wayland_sig = wayland_item["sig"] if wayland_item else None
                current_x11_sig = x11_item["sig"] if x11_item else None

                if current_wayland_sig and current_wayland_sig != last_wayland_sig:
                    if current_wayland_sig != mirrored_to_wayland_sig and write_x11_clipboard(wayland_item):
                        log(f"[Wayland -> X11] {wayland_item['mime']}")
                        mirrored_to_x11_sig = current_wayland_sig
                    last_wayland_sig = current_wayland_sig
                elif current_wayland_sig is None:
                    last_wayland_sig = None

                if current_x11_sig and current_x11_sig != last_x11_sig:
                    if current_x11_sig != mirrored_to_x11_sig and write_wayland_clipboard(x11_item):
                        log(f"[X11 -> Wayland] {x11_item['mime']}")
                        mirrored_to_wayland_sig = current_x11_sig
                    last_x11_sig = current_x11_sig
                elif current_x11_sig is None:
                    last_x11_sig = None


        if __name__ == "__main__":
            sys.exit(main())
      '';

      wlX11Clipsync = pkgs.writeShellApplication {
        name = "wl-x11-clipsync";
        runtimeInputs = with pkgs; [
          python3
          wl-clipboard
          xclip
        ];
        text = ''
          exec python3 ${clipSyncScript} "$@"
        '';
        meta = {
          description = "Bridge Wayland and X11 clipboards for native-Wayland QQ";
          mainProgram = "wl-x11-clipsync";
          platforms = pkgs.lib.platforms.linux;
        };
      };
    in
    {
      packages."wl-x11-clipsync" = wlX11Clipsync;
    };
}
