{
  description = "Life Through Logic";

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

        dev_pkgs = with pkgs; [
          git
          opencode
          uv
        ];

        doc_pkgs = with pkgs; [
          pandoc
          quarto
          tectonic
        ];

        fmt_pkgs = with pkgs; [
          treefmt

          nixfmt
          prettier
          taplo
        ];
      in
      {
        devShells = {
          # Minimal shell used by CI to render the site for GitHub Pages.
          docs = pkgs.mkShell {
            packages = doc_pkgs;
          };

          default = pkgs.mkShell {
            packages =
              with pkgs;
              [
                cairo
                cmake
                pkgconf
              ]
              ++ dev_pkgs
              ++ doc_pkgs
              ++ fmt_pkgs;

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
