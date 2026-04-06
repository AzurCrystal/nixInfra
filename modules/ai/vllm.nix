{
  flake.modules.nixos.ai =
    { ... }:
    {
      # Docker Only
      virtualisation.oci-containers.containers.vllm = {
        image = "vllm/vllm-openai:latest";
        ports = [
          "8000:8000"
        ];
        volumes = [
          "huggingface:/root/.cache/huggingface"
        ];
        extraOptions = [
          "--ipc=host"
          "--device=nvidia.com/gpu=all"
        ];
        cmd = [
          "--model"
          "ELVISIO/Qwen3-30B-A3B-AWQ"
          "--enable-auto-tool-choice"
          "--tool-call-parser"
          "hermes"
          "--reasoning-parser"
          "qwen3"
          "--max-model-len"
          "40960"
          "--gpu_memory_utilization"
          "0.75"
        ];
        autoStart = false;
      };
    };
}
