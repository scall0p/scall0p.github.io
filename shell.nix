{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    (pkgs.ruby_3_1.withPackages (ps: with ps; [
      bundler
      json
      bigdecimal
      google-protobuf
    ]))
    gcc
    gnumake42
    pkg-config
    zlib
    libyaml
    libffi
    openssl
  ];

  shellHook = ''
    export GEM_HOME=$PWD/.gems
    export PATH=$GEM_HOME/bin:$PATH
    export BUNDLE_PATH=$GEM_HOME
    echo "Ambiente Jekyll carregado. Execute: bundle install"
  '';
}
