{
  description = "logic in life flake";

  inputs = {
    flake-utils = {
      url = "github:numtide/flake-utils";
    };

    nixpkgs = {
      url = "github:nixos/nixpkgs/nixpkgs-unstable";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;

          config = {
            allowUnfree = true;
          };
        };
      in
      {
        devShells = {
          default = pkgs.mkShell {
            packages = with pkgs; [
              pandoc
              quarto
              tectonic
              uv

              cairo
              cmake
              pkgconf

              treefmt

              nixfmt
              prettier
              taplo
            ];

            shellHook = ''
              							export QUARTO_PYTHON=./.venv/bin/python

              							if [! -d .venv]; then
              								uv venv
              							fi

              							source ./.venv/bin/activate

              							uv sync
              						'';
          };
        };
      }
    );
}
