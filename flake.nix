{
  description = "Your new nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # nixpkgs.url = "github:numtide/nixpkgs-unfree/nixos-23.11";

    # You can access packages and modules from different nixpkgs revs
    # at the same time. Here's an working example:
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    # Also see the 'unstable-packages' overlay at 'overlays/default.nix'.
    nixpkgs-unfree.url = "github:SomeoneSerge/nixpkgs-unfree";
    nixpkgs-unfree.inputs.nixpkgs.follows = "nixpkgs-unstable";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";

      # Optional but recommended to limit the size of your system closure.
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openconnect-sso.url = "github:moinakb001/openconnect-sso";

    # TODO: Add any other flake you might need
    # hardware.url = "github:nixos/nixos-hardware";
    
    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";


    yuzu.url = "git+https://codeberg.org/K900/yuzu-flake";
    nix-gaming.url = "github:fufexan/nix-gaming";

    # Shameless plug: looking for a way to nixify your themes and make
    # everything match nicely? Try nix-colors!
    # nix-colors.url = "github:misterio77/nix-colors";
  };
  nixConfig = {
    extra-substituters = [
      "http://livy.cachix.org"
      "https://cuda-maintainers.cachix.org"
      "https://nixpkgs-unfree.cachix.org"
      "https://numtide.cachix.org"
    ];
    extra-trusted-public-keys = [
      "livy.cachix.org-1:ZkR6C5WqcH0vb4Ju1h4lnrtUw8zS0dL+TijCritCrus="
      "cuda-maintainers.cachix.org-1:0dq3bujKpuEPMCX6U4WylrUDZ9JyUG0VpVZa7CNfq5E="
      "nixpkgs-unfree.cachix.org-1:hqvoInulhbV4nJ9yJOEr+4wxhDV4xq2d1DK7S6Nj6rs="
      "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
    ];
  };
  outputs = {
    self,
    nixpkgs,
    nixpkgs-unstable,
    nixpkgs-unfree,
    lanzaboote,
    home-manager,
    nixos-hardware,
    disko,
    plasma-manager,
    yuzu,
    nix-gaming,
    ...
  } @ inputs: 
  let
    inherit (self) outputs;
    forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" ];
    system = "x86_64-linux";  # Define the system here
    pkgs = nixpkgs.legacyPackages.${system};
    unstable = import nixpkgs-unstable {inherit system; config.allowUnfree = true; };
  in {
    # Your custom packages
    # Accessible through 'nix build', 'nix shell', etc
    packages = forAllSystems (sys:
      (import ./pkgs nixpkgs.legacyPackages.${sys})
      // {
        xps-installer-iso = self.nixosConfigurations.xps-installer.config.system.build.isoImage;
      });
    # Formatter for your nix files, available through 'nix fmt'
    # Other options beside 'alejandra' include 'nixpkgs-fmt'
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    # Your custom packages and modifications, exported as overlays
    overlays = import ./overlays {inherit inputs;};
    # Reusable nixos modules you might want to export
    # These are usually stuff you would upstream into nixpkgs
    nixosModules = import ./modules/nixos;
    # Reusable home-manager modules you might want to export
    # These are usually stuff you would upstream into home-manager
    homeManagerModules = import ./modules/home-manager;
    # NixOS configuration entrypoint
    # Available through 'nixos-rebuild --flake .#your-hostname'
    nixosConfigurations = {
      nixpc = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs outputs unstable;};
        modules = [
          # > Our main nixos configuration file <
          lanzaboote.nixosModules.lanzaboote
          ./nixos/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.extraSpecialArgs = { inherit inputs outputs unstable; };
            home-manager.users.carlo.imports = [ ./home-manager/home.nix ];
            home-manager.sharedModules = [ plasma-manager.homeManagerModules.plasma-manager ];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
          }
          # ./nixos/rescue_boot.nix
        ];
      };

      xps = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs outputs;};
        modules = [
          nixos-hardware.nixosModules.dell-xps-15-7590-nvidia
          disko.nixosModules.disko
          ./hosts/xps/disko.nix
          ./hosts/xps/default.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.extraSpecialArgs = {inherit inputs outputs;};
            home-manager.users.carlo.imports = [./home-manager/xps.nix];
            home-manager.sharedModules = [plasma-manager.homeManagerModules.plasma-manager];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
          }
        ];
      };

      xps-installer = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs outputs;};
        modules = [
          ./hosts/xps-installer/default.nix
        ];
      };
    };
  };
}
