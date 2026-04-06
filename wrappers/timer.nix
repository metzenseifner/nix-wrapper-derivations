{ pkgs, ... }:
pkgs.writeShellApplication {
  name = "timer";
  runtimeInputs = [ pkgs.time ];
  text = ''
    exec time -v "$@"
  '';
}
