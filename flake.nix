{
  description = "Biscotty's Workshop";

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    # home-manager.url = "github:nix-community/home-manager/release-26.11";
    # home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # sops-nix = {
    #   url = "github:Mic92/sops-nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # yazi.url = "github:sxyazi/yazi";
    # snowfall-lib = {
    #   url = "github:snowfallorg/lib";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # neovim = {
    #   url = "github:jakehamilton/neovim";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  # outputs = { self, nixpkgs, home-manager, sops-nix, yazi, ... } @inputs: 
  outputs = { self, ... } @inputs: 
    let
      inherit (import ./.tack) nixpkgs;
      pins = import ./.tack;
      system = "aarch64-linux";
      lib = nixpkgs.lib;
      pkgs = nixpkgs.legacyPackages.${system};
    in {
    nixosConfigurations."rpi" = lib.nixosSystem {
    inherit system;
        specialArgs = { inherit inputs; };
        modules = [ 
          ./configuration.nix 
          pins.sops-nix.nixosModules.sops
          pins.nix-index-database.nixosModules.default
        ];
      };
    homeConfigurations."biscotty" = pins.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs; };
        modules = [ 
          ./biscotty/home.nix
          #({ pkgs, ... }: {
            #home.packages = [ yazi.packages.${pkgs.system}.default ];
          #})
        ];
      };
    };
}
