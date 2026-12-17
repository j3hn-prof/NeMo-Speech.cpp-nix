{
  description = "Nix package for the NeMo-Speech C/C++ SDK";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0";

    nemoSrc = {
      url = "github:NVIDIA/NeMo-Speech.cpp/v0.3.1";
      flake = false;
    };

    llamaSrc = {
      url = "github:ggml-org/llama.cpp/bd4f514db14d87fded667787a7a963bfbaa98e89";
      flake = false;
    };
  };

  outputs =
    { self, ... }@inputs:
    let
      inherit (inputs.nixpkgs) lib;

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f:
        lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import inputs.nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };
          }
        );
    in
    {
      packages = forEachSupportedSystem (
        { pkgs, ... }: {
          nemo-speech-sdk = pkgs.callPackage ./nix/package.nix {
            inherit (inputs) nemoSrc llamaSrc;
          };
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.nemo-speech-sdk;
        }
      );

      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              self.formatter.${system}
            ];
          };
        }
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt);
    };
}
