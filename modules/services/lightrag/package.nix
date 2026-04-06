{ ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      ...
    }:
    let
      lightrag = pkgs.callPackage (
        {
          fetchurl,
          python3Packages,
        }:

        let
          ascii-colors = python3Packages.buildPythonPackage rec {
            pname = "ascii-colors";
            version = "0.11.21";

            src = fetchurl {
              url = "https://files.pythonhosted.org/packages/7e/0b/2347b19759b3b9b1ba4182793fd6674e691b29adc24ab8de9e25b643215b/ascii_colors-0.11.21-py3-none-any.whl";
              hash = "sha256-aSPmfqFebMAP2VtAPGRtKiaicWUDBlAJBfryGehKmOY=";
            };

            format = "wheel";

            propagatedBuildInputs = [ python3Packages.wcwidth ];

            dontCheckRuntimeDeps = true;

            doCheck = false;
          };

          nano-vectordb = python3Packages.buildPythonPackage rec {
            pname = "nano-vectordb";
            version = "0.0.4.3";

            src = fetchurl {
              url = "https://files.pythonhosted.org/packages/9b/d8/f1876f59916da0a2147e63066650c46bf7992828a9e92f1b4e3b695f1fb0/nano_vectordb-0.0.4.3-py3-none-any.whl";
              hash = "sha256-G3BAGlTAL6v3ZRW137YwB2Q0VH7TxoYYKO6HcbbdfBk=";
            };

            format = "wheel";

            propagatedBuildInputs = [ python3Packages.numpy ];

            dontCheckRuntimeDeps = true;

            doCheck = false;
          };

          pipmaster = python3Packages.buildPythonPackage rec {
            pname = "pipmaster";
            version = "1.1.2";

            src = fetchurl {
              url = "https://files.pythonhosted.org/packages/34/d6/c9f284e14a321b6dae3ae1df9a83f5fbd2186fb7be0fb2c848c3b82f381b/pipmaster-1.1.2-py3-none-any.whl";
              hash = "sha256-kYD8uYdRC9x/cKqmAdrc7ItvRORBT/A8FSUOK/CQBEI=";
            };

            format = "wheel";

            propagatedBuildInputs = [
              python3Packages.packaging
              ascii-colors
            ];

            dontCheckRuntimeDeps = true;

            doCheck = false;
          };
        in
        python3Packages.buildPythonApplication rec {
          pname = "lightrag";
          version = "1.4.11";

          format = "wheel";
          dontUseNinjaBuild = true;
          dontUseNinjaInstall = true;
          dontUseNinjaCheck = true;
          dontCheckRuntimeDeps = true;

          src = fetchurl {
            url = "https://files.pythonhosted.org/packages/c0/4e/1ad0737ab1faa44aa35acd32e3002a9b2ec766ee1f364c92509db6435f39/lightrag_hku-1.4.11-py3-none-any.whl";
            hash = "sha256-gEJi0v4YlqNuyM49+xIp3W+RAbQuObVSjaCoH0Gl80w=";
          };

          propagatedBuildInputs = [
            python3Packages.aiofiles
            python3Packages.aiohttp
            ascii-colors
            python3Packages.asyncpg
            python3Packages.bcrypt
            python3Packages.configparser
            python3Packages.distro
            python3Packages.fastapi
            python3Packages.google-api-core
            python3Packages.google-genai
            python3Packages.gunicorn
            python3Packages.httpcore
            python3Packages.httpx
            python3Packages.jiter
            python3Packages.json-repair
            nano-vectordb
            python3Packages.networkx
            python3Packages.numpy
            python3Packages.openai
            python3Packages.openpyxl
            python3Packages.packaging
            python3Packages.pandas
            pipmaster
            python3Packages.pgvector
            python3Packages.psutil
            python3Packages.pycryptodome
            python3Packages.pydantic
            python3Packages.pyjwt
            python3Packages.pypdf
            python3Packages.pypinyin
            python3Packages.qdrant-client
            python3Packages.neo4j
            python3Packages.python-docx
            python3Packages.python-dotenv
            python3Packages.python-jose
            python3Packages.python-multipart
            python3Packages.python-pptx
            python3Packages.pytz
            python3Packages.setuptools
            python3Packages.tenacity
            python3Packages.tiktoken
            python3Packages.uvicorn
            python3Packages.xlsxwriter
          ];

          doCheck = false;

          pythonImportsCheck = [
            "lightrag"
          ];

          meta = with lib; {
            description = "Simple and fast retrieval-augmented generation server";
            homepage = "https://github.com/HKUDS/LightRAG";
            license = licenses.mit;
            mainProgram = "lightrag-server";
            platforms = platforms.unix;
          };
        }
      ) { };
    in
    {
      packages.lightrag = lightrag;
    };
}
