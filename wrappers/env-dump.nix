{ pkgs, ... }:
pkgs.writeShellApplication {
  # injects set -euo pipefail automatically, plus runs shellcheck on your script at build time. The most opinionated/safe option.
  name = "env-dump";
  # hermetically sealed dependencies (only ref the Nix Store) - from alchemist Hermes Trismegistus, meaning airtight
  runtimeInputs = [ pkgs.coreutils ];
  text = ''
    env | sort >&2
    exec "$@"
  '';
}
