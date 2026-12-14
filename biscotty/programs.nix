{ config, pkgs, ... }:

{
  programs = {

    # git = {
    #   enable = true;
    # #   # settings = {
    # #   #   userName = "biscotty666";
    # #   # userEmail = "biscotty666@gmail.com";
    # #   };
    # #   # extraConfig = {
    # #   #   push = { autoSetupRemote = true; };
    # #   # };
    # };

    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    # lsd = {
    #   enable = true;
    # };

    zellij = {
      enable = true;
#      enableZshIntegration = true;
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
