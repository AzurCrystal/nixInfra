{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      onnxModel = pkgs.callPackage (
        {
          lib,
          fetchurl,
          gnutar,
          stdenvNoCC,
        }:
        stdenvNoCC.mkDerivation rec {
          pname = "mcp-memory-service-onnx-model";
          version = "10.26.5";

          src = fetchurl {
            url = "https://chroma-onnx-models.s3.amazonaws.com/all-MiniLM-L6-v2/onnx.tar.gz";
            hash = "sha256-kT1zAM6uOy28LFDR3kuqyrS+e5OASRwn+rdBhhahbsM=";
          };

          nativeBuildInputs = [ gnutar ];

          dontUnpack = true;
          dontConfigure = true;
          dontBuild = true;
          doCheck = false;

          installPhase = ''
            runHook preInstall

            mkdir -p "$out"
            tar -xzf "$src" -C "$out"

            runHook postInstall
          '';

          meta = with lib; {
            description = "ONNX embedding model data for mcp-memory-service";
            homepage = "https://github.com/doobidoo/mcp-memory-service";
            license = licenses.asl20;
            platforms = platforms.unix;
          };
        }
      ) { };

      mcp-memory-service = pkgs.callPackage (
        {
          lib,
          fetchurl,
          python3Packages,
        }:
        python3Packages.buildPythonApplication rec {
          pname = "mcp-memory-service";
          version = "10.26.5";

          format = "wheel";
          dontUseNinjaBuild = true;
          dontUseNinjaInstall = true;
          dontUseNinjaCheck = true;
          dontCheckRuntimeDeps = true;

          src = fetchurl {
            url = "https://files.pythonhosted.org/packages/9b/00/13dbcb4a3fbdda0d48855195ec99fa18ea944b0c572352806fcedc75e493/mcp_memory_service-10.26.5-py3-none-any.whl";
            hash = "sha256-wPVNc/Wg81QSMGzplN3wPbKvK0dXv/d6kxZ70jgsq0I=";
          };

          propagatedBuildInputs = [
            python3Packages.aiofiles
            python3Packages.aiohttp
            python3Packages.aiosqlite
            python3Packages.apscheduler
            python3Packages.authlib
            python3Packages.chardet
            python3Packages.click
            python3Packages.cryptography
            python3Packages.fastapi
            python3Packages.httpx
            python3Packages.mcp
            python3Packages.numpy
            python3Packages.onnxruntime
            python3Packages.psutil
            python3Packages.pyjwt
            python3Packages.pypdf
            python3Packages."python-dotenv"
            python3Packages."python-multipart"
            python3Packages.requests
            python3Packages."sentence-transformers"
            python3Packages.torch
            python3Packages."typing-extensions"
            python3Packages."sqlite-vec"
            python3Packages."sse-starlette"
            python3Packages.tokenizers
            python3Packages.uvicorn
            python3Packages.zeroconf
          ];

          doCheck = false;

          passthru.onnxModel = onnxModel;

          meta = with lib; {
            description = "Persistent shared memory service for AI agents and MCP clients";
            homepage = "https://github.com/doobidoo/mcp-memory-service";
            license = licenses.asl20;
            mainProgram = "memory";
            platforms = platforms.unix;
          };
        }
      ) { };
    in
    {
      packages = {
        inherit
          mcp-memory-service
          ;
        mcp-memory-service-onnx-model = onnxModel;
      };
    };
}
