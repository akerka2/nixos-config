{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
      
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/cachix";
    umbriel.url  = "github:noctalia-dev/umbriel/cachix";
  };

  outputs = inputs@{ self, nixpkgs, home-manager, noctalia, noctalia-greeter, ... }: {
    nixosConfigurations.yggdrasil = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        ./desktop/configuration.nix
        ./desktop/hardware-configuration.nix

        inputs.noctalia-greeter.nixosModules.default # модуль гритера (NixOS)
        inputs.umbriel.nixosModules.default
        
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.sharedModules = [
            inputs.noctalia.homeModules.default        # модуль noctalia (home-manager) 
          ];
          home-manager.users.akerka = { imports = [
            ./home.nix
            ./desktop/home.nix
          ];};
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
    
    nixosConfigurations.conceptd = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; }; 
      modules = [
        ./configuration.nix
        ./laptop/configuration.nix
        ./laptop/hardware-configuration.nix
       
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.akerka = { imports = [
            ./home.nix
            ./laptop/home.nix
          ];};
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };    
  };
}
