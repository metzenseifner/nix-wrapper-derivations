{ pkgs, ... }:
pkgs.writeShellApplication {
  # injects set -euo pipefail automatically, plus runs shellcheck on your script at build time. The most opinionated/safe option.
  name = "retry";
  # hermetically sealed dependencies (only ref the Nix Store) - from alchemist Hermes Trismegistus, meaning airtight
  runtimeInputs = [ pkgs.coreutils ];
  text = ''
    max=''${RETRY_MAX:-3}
     delay=''${RETRY_DELAY:-1}
     attempt=0
     while [ $attempt -lt $max ]; do
       "$@" && exit 0
       attempt=$((attempt + 1))
       echo "[retry] attempt $attempt/$max failed, waiting ''${delay}s" >&2
       sleep "$delay"
     done
     echo "[retry] all $max attempts failed" >&2
     exit 1
  '';
}
