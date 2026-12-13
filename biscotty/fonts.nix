{ config, pkgs, ... }:

{
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    #google-fonts
    #dina-font
    font-awesome
    ubuntu-classic
#    powerline-fonts
    proggyfonts
    nerd-fonts.noto 
    nerd-fonts.roboto-mono
    nerd-fonts.fira-code
    nerd-fonts.mononoki
    # (nerdfonts.override { fonts = [ 
    #    "FantasqueSansMono" 
    #    "FiraCode"
    #    "DroidSansMono"
    #  ]; })
  ];
}
