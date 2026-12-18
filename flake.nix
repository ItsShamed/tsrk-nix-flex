# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  description = ''
    Opinionated NixOS base configuration.
  '';

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgsUnstable.url = "nixpkgs/nixos-unstable";
    nixpkgs_teleport_15.url = "github:nixos/nixpkgs?rev=8125d74e21449e7ba702af890297a8bb9dc5f273";
    # nixpkgsMaster.url = "github:NixOS/nixpkgs/master";

    nixgl = {
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    futils.url = "flake-utils";
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };

    nix-gaming.url = "github:fufexan/nix-gaming";

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "nixos-hardware";
    nix-cachyos.url = "github:xddxdd/nix-cachyos-kernel/release";

    home-manager = {
      url = "home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:nix-community/nixvim/nixos-26.11";

    agenix.url = "github:ryantm/agenix";
    git-hooks.url = "github:cachix/git-hooks.nix";

    pano-scrobbler.url = "github:kawaiiDango/pano-scrobbler-flake";

    nix-on-droid = {
      url = "github:nix-community/nix-on-droid";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    disko.url = "disko";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgsUnstable,
      nixpkgs_teleport_15,
      # , nixpkgsMaster
      nixgl,

      futils,
      nixvim,
      git-hooks,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      inherit (futils.lib) eachDefaultSystem;
      commonArgs = {
        inherit
          lib
          self
          inputs
          pkgSet
          ;
      };

      importPkgs =
        pkgs: system: withOverlays: extraAttrs:
        import pkgs {
          inherit system;
          config = {
            allowUnfree = true;
            android_sdk.accept_license = true;
            permittedInsecurePackages = import ./hall-of-shame.nix;
          };
          overlays = [
            nixgl.overlay
          ]
          ++ (builtins.attrValues (
            removeAttrs (import ./pkgs/as-overlays.nix) [
              "all"
              "default"
            ]
          ))
          ++ (lib.lists.optionals withOverlays (
            builtins.attrValues (import ./overlays commonArgs)
          ));
        }
        // extraAttrs;

      defaultPkgSet = system: {
        pkgs = importPkgs nixpkgs system true { };
        pkgsUnstable = importPkgs nixpkgsUnstable system false { };
        pkgsTeleport = importPkgs nixpkgs_teleport_15 system false { };
        # pkgsMaster = importPkgs nixpkgsMaster system false;
      };

      systemPkgSet = {
        "x86_64-linux" = {
          pkgsZen4 = importPkgs nixpkgs "x86_64-linux" false {
            localSystem = {
              gcc = rec {
                arch = "znver4";
                tune = arch;
              };
              system = "x86_64-linux";
            };
          };
        };
      };

      pkgSet = lib.genAttrs futils.lib.defaultSystems (
        system: (defaultPkgSet system) // (systemPkgSet.${system} or { })
      );

      linuxOutputs =
        let
          system = "x86_64-linux";
          baseOverlays =
            (import ./pkgs/as-overlays.nix) // (import ./overlays commonArgs);
          allOverlays =
            self: super:
            lib.lists.foldl' (prev: o: prev // o) { } (
              lib.mapAttrsToList (_: overlay: overlay self super) baseOverlays
            );
        in
        {
          nixosModules =
            (import ./modules/system commonArgs)
            // (import ./modules/overlays-as-modules.nix {
              inherit lib pkgSet;
              inherit (self) overlays homeManagerModules;
            }).nixos
            // (import ./profiles/system commonArgs)
            // {
              all = lib.modules.importApply ./modules/system/all.nix commonArgs;
              default = self.nixosModules.all;
            };

          homeManagerModules =
            (import ./modules/home commonArgs)
            // (import ./modules/overlays-as-modules.nix {
              inherit lib pkgSet;
              inherit (self) overlays homeManagerModules;
            }).homeManager
            // (import ./profiles/home commonArgs)
            // {
              all = lib.modules.importApply ./modules/home/all.nix commonArgs;
              default = self.homeManagerModules.all;
            };

          nixvimModules.default = lib.modules.importApply ./modules/nvim commonArgs;

          lspHints = import ./lsp-hints.nix commonArgs;

          lib = import ./lib {
            inherit
              lib
              self
              pkgSet
              inputs
              ;
          };

          homeConfigurations = import ./homes { inherit lib self; };

          nixOnDroidConfigurations = import ./android (
            lib.recursiveUpdate inputs {
              inherit lib inputs;
              system = "aarch64-linux";
              pkgSet = pkgSet."aarch64-linux";
            }
          );

          nixosConfigurations = import ./hosts (
            lib.recursiveUpdate inputs {
              inherit lib system;
              pkgSet = pkgSet.${system};
            }
          );

          overlays = baseOverlays // {
            all = allOverlays;
            default = self.overlays.all;
          };
        };

      allOutputs = eachDefaultSystem (
        system:
        let
          inherit (pkgSet.${system}) pkgs;
        in
        {
          pkgSet = pkgSet.${system};

          formatter =
            let
              config = self.checks.${system}.pre-commit-check.config;
              inherit (config) package configFile;
            in
            pkgs.writeShellScriptBin "pre-commit-run" ''
              ${lib.getExe package} run --all-files --config ${configFile}
            '';

          checks.pre-commit-check = git-hooks.lib.${system}.run {
            src = ./.;
            hooks = {
              deadnix = {
                enable = true;
                settings = {
                  edit = true;
                  noUnderscore = true;
                };
              };
              nixfmt = {
                enable = true;
                settings.width = 80;
              };
            };
          };

          packages = (import ./pkgs { inherit lib pkgs; }) // {
            nvim-cirno = nixvim.legacyPackages.${system}.makeNixvimWithModule {
              module = self.nixvimModules.default;
            };
          };

          devShells.default =
            let
              packages = with pkgs; [
                nix-output-monitor
                eww
                nh
                playerctl
                nixfmt
                nix-init
                nurl
                inputs.agenix.packages.${system}.default
              ];

              scripts =
                let
                  names = [
                    ./bump-copyright-years.sh
                    ./gc.sh
                    ./get_option.sh
                    ./rebuild-os.sh
                    ./rotate_bootstrap_keys.sh
                    ./run-vm.sh
                  ];
                  mkCopy =
                    x:
                    let
                      binPath = lib.removeSuffix ".sh" "${baseNameOf x}";
                    in
                    ''
                      cp ${x} $out/bin/${binPath}
                    '';
                in
                pkgs.runCommand "tsrk-scripts" { } ''
                  mkdir -p $out/bin
                  ${lib.concatMapStringsSep "\n" mkCopy names}
                '';

              inherit (self.checks.${system}.pre-commit-check)
                shellHook
                enabledPackages
                ;
            in
            pkgs.mkShellNoCC {
              name = "tsrk";
              inherit shellHook;
              buildInputs = enabledPackages ++ packages ++ [ scripts ];
              packages = packages ++ [ scripts ];
            };
        }
      );
    in
    lib.recursiveUpdate linuxOutputs allOutputs;
}
