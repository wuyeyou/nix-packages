{
  system ? builtins.currentSystem,
  overlays ? [ ],
  nixpkgs ? (builtins.getFlake (toString ./.)).inputs.nixpkgs,
}:
let
  pkgs = import nixpkgs {
    inherit system overlays;
    config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) [ "harmonyos-sans" "obsidian" ];
  };
in {
  cherry-studio = pkgs.callPackage ./packages/cherry-studio.nix { };
  obsidian = pkgs.callPackage ./packages/obsidian.nix { };
  wordcraft = pkgs.callPackage ./packages/wordcraft.nix { };
  gridcraft = pkgs.callPackage ./packages/gridcraft.nix { };
  deckcraft = pkgs.callPackage ./packages/deckcraft.nix { };
  lyrune = pkgs.callPackage ./packages/lyrune.nix { };
  arcmd = pkgs.callPackage ./packages/arcmd.nix { };
  freshgram = pkgs.callPackage ./packages/freshgram.nix { };
  astragram = pkgs.callPackage ./packages/astragram.nix { };
  rustdesk = pkgs.callPackage ./packages/rustdesk.nix { };
  mihomo = pkgs.callPackage ./packages/mihomo.nix { };
  rime-wanxiang = pkgs.callPackage ./packages/rime-wanxiang.nix { };
  rime-lmdg = pkgs.callPackage ./packages/rime-lmdg.nix { };
  visor = pkgs.callPackage ./packages/visor.nix { };
  harmonyos-sans = pkgs.callPackage ./packages/harmonyos-sans.nix { };
}
