{ config, pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;
  home.packages = with pkgs; [
    #ccl
    starship
    inetutils
    chroma
    # for kitty
    kitty
    kitty-img
    kitty-themes
    pixcat
    termpdfpy
    catimg
    gephi
    ueberzugpp
    pandoc
    zoxide
  ];
}
