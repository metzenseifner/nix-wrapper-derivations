{ pkgs, ... }:
pkgs.writeShellScriptBin "on-fail" ''
  callback="$1"; shift
  "$@"
  code=$?
  if [ $code -ne 0 ]; then
    FAIL_EXIT_CODE=$code FAIL_CMD="$*" eval "$callback"
  fi
  exit $code
''
