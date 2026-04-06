{ pkgs, ... }:
pkgs.writeShellScriptBin "mem-limit" ''
  limit=''${MEM_LIMIT_MB:-512}
  ulimit -v $((limit * 1024))
  exec "$@"
''
