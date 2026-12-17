{ ... }:

{
  flake.modules.homeManager.packages = { inputs, pkgs, ... }: {
    home.packages = with pkgs; [
      tidal-hifi
      logseq
      signal-desktop
      inputs.antigravity-nix.packages.x86_64-linux.google-antigravity-cli
      ghidra
      brave
      bruno
      plantuml
      libreoffice-qt
      zettlr
      burpsuite
      wireshark
    ];
  };
}
