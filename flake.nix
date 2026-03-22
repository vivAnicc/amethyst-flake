{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    utils = {
      url = "github:vivAnicc/nix-utils";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    src = {
      url = "github:ChrisDKN/Amethyst-Mod-Manager/v1.0.9";
      flake = false;
    };
  };

  outputs = { utils, nixpkgs, src, ... }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
    libs = [
      pkgs.python3Packages.customtkinter 
      pkgs.python3Packages.py7zr 
      pkgs.python3Packages.libarchive-c 
      pkgs.python3Packages.pillow 
      pkgs.python3Packages.lz4 
      pkgs.python3Packages.zstandard 
      pkgs.python3Packages.requests 
      pkgs.python3Packages.websocket-client 
      pkgs.python3Packages.keyring 
      pkgs.python3Packages.jeepney 
      pkgs.python3Packages.importlib-metadata 
      pkgs.python3Packages.backports-tarfile 
      pkgs.python3Packages.importlib-metadata 
      pkgs.python3Packages.msgpack 
      pkgs.python3Packages.tkinter 
    ];
    python = pkgs.python3.withPackages (_: libs);
  in {
    packages.${system} = rec {
      default = amethyst;

      amethyst = utils.lib.mkDerivation {
        name = "amethyst";
        version = "1.0.9";
        inherit system src;
        script = #bash
        ''
          mkdir -p $out/bin

          cat > $out/bin/amethyst << EOF
#!${pkgs.bash}/bin/bash
cd ${src}/src
${python}/bin/python3 gui.py "\$@"
EOF
          chmod +x $out/bin/amethyst

          cat > $out/bin/amethyst-cli << EOF
#!${pkgs.bash}/bin/bash
cd ${src}/src
${python}/bin/python3 cli.py "\$@"
EOF
          chmod +x $out/bin/amethyst-cli
        '';
      };
    };
  };
}
