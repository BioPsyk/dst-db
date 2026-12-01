{
  description = "dst-data-cleaner";

  nixConfig.bash-prompt = "\[dev\]$ ";

  inputs = {
    nixpkgs.url     = github:NixOS/nixpkgs/nixos-26.05;
    crane.url       = github:ipetkov/crane;
    flake-utils.url = github:numtide/flake-utils;
  };

  outputs = { self, nixpkgs, crane, flake-utils, ... }:
  flake-utils.lib.eachDefaultSystem (
    system:
    let
      pkgs     = nixpkgs.legacyPackages.${system};
      version  = pkgs.lib.removeSuffix "\n" (builtins.readFile ./VERSION);
      craneLib = crane.mkLib pkgs;

      sks_codes = pkgs.callPackage ./nix/sks-codes/default.nix {
        inherit (pkgs);
      };

      commonArgs = {
        inherit version;

        src               = craneLib.cleanCargoSource ./.;
        strictDeps        = true;
        buildInputs       = with pkgs; [ duckdb ];
        nativeBuildInputs = with pkgs; [ pkg-config ];

        DSTDB_SKS_CODES    = sks_codes;
        DUCKDB_LIB_DIR     = "${pkgs.duckdb}/lib";
        DUCKDB_INCLUDE_DIR = "${pkgs.duckdb}/include";
      };

      dst-db = craneLib.buildPackage (
        commonArgs
        // {
          cargoArtifacts = craneLib.buildDepsOnly commonArgs;
        }
      );

      cargoArtifacts = craneLib.buildDepsOnly commonArgs;
    in
    {
      checks = {
        inherit dst-db;
      };

      packages = {
        default = dst-db;

        dockerImage = pkgs.dockerTools.buildLayeredImage {
          name = "biopsyk/dst-db";
          tag  = version;

          contents = [
            pkgs.dockerTools.usrBinEnv
            pkgs.dockerTools.binSh
            pkgs.coreutils
            pkgs.bashInteractive
            dst-db
          ];

          config = {
            Entrypoint = [ "${dst-db}/bin/dst-db" ];
          };
        };
      };

      apps.default = flake-utils.lib.mkApp {
        drv = dst-db;
      };

      devShells.default = craneLib.devShell {
        inputsFrom = [ cargoArtifacts ];
        packages = with pkgs; [
          rust-analyzer
        ];

        shellHook = ''
          if [ ! -d target ]; then
            echo "Copying pre-built Cargo target artifacts from Nix store..."
            cp -r ${cargoArtifacts}/target ./target
            chmod -R u+w ./target
          fi

          export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}:$LD_LIBRARY_PATH"
        '';

        DSTDB_SKS_CODES_PATH = sks_codes;
      };
    }
  );
}
