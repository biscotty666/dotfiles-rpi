{
  description = "Biscotty's Workshop";

  inputs = {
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
        ];
      };
    };
}
