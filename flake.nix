{
  description = "Composable process wrappers";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;

      forEachSystem =
        f: lib.genAttrs lib.systems.flakeExposed (system: f nixpkgs.legacyPackages.${system});

      mkWrappers = pkgs: {
        timer = import ./wrappers/timer.nix { inherit pkgs; };
        env-dump = import ./wrappers/env-dump.nix { inherit pkgs; };
        log-affix = import ./wrappers/log-affix.nix { inherit pkgs; };
        retry = import ./wrappers/retry.nix { inherit pkgs; };
        cpu-pin = import ./wrappers/cpu-pin.nix { inherit pkgs; };
        memory-limit = import ./wrappers/memory-limit.nix { inherit pkgs; };
        on-fail = import ./wrappers/on-fail.nix { inherit pkgs; };
      };

      wrappersList =
        pkgs: wrappers: map (k: wrappers.${k}) (lib.sort lib.lessThan (builtins.attrNames wrappers));

      perSystem =
        pkgs:
        let
          wrappers = mkWrappers pkgs;
        in
        {
          packages = wrappers // {
            pipeline = pkgs.writeShellApplication {
              name = "pipeline";
              runtimeInputs = wrappersList pkgs wrappers;
              text = ''exec retry timer env-dump log-affix "$@"'';
            };
          };

          apps.default = {
            type = "app";
            program = "${self.packages.${pkgs.system}.pipeline}/bin/pipeline";
          };
        };
    in
    {
      packages = forEachSystem (pkgs: (perSystem pkgs).packages);
      apps = forEachSystem (pkgs: (perSystem pkgs).apps);

      nixosModules.default =
        {
          config,
          pkgs,
          lib,
          ...
        }:
        let
          wrappers = mkWrappers pkgs;
        in
        {
          options.wrappers.enable = lib.mkEnableOption "wrappers";
          config = lib.mkIf config.wrappers.enable {
            environment.systemPackages = wrappersList pkgs wrappers;
          };
        };
    };
}
