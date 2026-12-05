{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self
    , nixpkgs
    , nixpkgs-stable
    , home-manager
    , ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
      lib = pkgs.lib // { custom = import ./lib { inherit pkgs; }; };
      paths = import ./config/paths.nix { inherit lib; };

      pinnedPkgs = let stable = with pkgs; [ discord ]; in
        lib.warnIf (stable != [ ]) "Pinned to stable: ${toString (map (p: p.pname) stable)}" stable;
    in
    {
      # Custom Packages
      packages.${system} = with nixpkgs.lib; mapAttrs'
        (fname: _: {
          name = removeSuffix ".nix" fname;
          value = pkgs.callPackage ./packages/${fname} { };
        })
        (builtins.readDir ./packages);

      # Overlays
      overlays.default = final: prev: {
        # Custom library overlay
        inherit lib;

        # Custom packages overlay
        custom = self.packages.${final.stdenv.hostPlatform.system};

        # Stable channel overlay
        stable = import nixpkgs-stable { inherit (final.stdenv.hostPlatform) system; config.allowUnfree = true; };
      } // prev.lib.genAttrs (map (pkg: pkg.pname) pinnedPkgs) (name: final.stable.${name});

      # NixOS configurations
      nixosConfigurations = nixpkgs.lib.genAttrs
        [ "Mainframe" "T14-gen3" "Nexus" ]
        (hostname: nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs lib paths; };

          modules = [
            ./modules
            ./extensions
            ./hosts/${hostname}

            home-manager.nixosModules.home-manager
            {
              nixpkgs.overlays = [ self.overlays.default ];

              nix.registry.nixpkgs.flake = nixpkgs;
              nix.registry.nixpkgs-stable.flake = nixpkgs-stable;
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
            }
          ];
        });
    };
}
