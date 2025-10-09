{
  description = "Jekyll blog dev environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-23.11";

  outputs = { nixpkgs, ... }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };
  in
  {
    devShells = {
      x86_64-linux = {
        default = pkgs.mkShell {
          buildInputs = with pkgs; [
            (pkgs.ruby_3_1.withPackages (ps: with ps; [
              bundler
              json
              bigdecimal
            ]))
            gcc
            gnumake42
            pkg-config
            libffi
            zlib
            libyaml
            openssl
	    protobuf
          ];

          shellHook = ''
            export GEM_HOME=$PWD/.gems
            export PATH=$GEM_HOME/bin:$PATH
            export BUNDLE_PATH=$GEM_HOME
            echo "Ambiente Jekyll com Flake pronto. Rode: bundle install"
          '';
        };
      };
    };
  };
}

