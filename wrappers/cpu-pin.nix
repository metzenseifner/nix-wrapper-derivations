{ pkgs, ... }:
pkgs.writeShellApplication {

  name = "cpu-pin";
  runtimeInputs = [ pkgs.util-linux ];
  text = ''
    cores="''${CPU_CORES:-0}"
    exec taskset -c "$cores" "$@"
  '';
}
# writeShellScriptBin "cpu-pin" "..." is equivalent to:
# stdenv.mkDerivation {
#   name = "cpu-pin";
#   dontUnpack = true;
#   installPhase = ''
#     mkdir -p $out/bin
#     cat > $out/bin/cpu-pin <<'SCRIPT'
#     #!/nix/store/<hash>-bash/bin/bash
#     cores=${CPU_CORES:-0}
#     exec /nix/store/<hash>-util-linux/bin/taskset -c "$cores" "$@"
#     SCRIPT
#     chmod +x $out/bin/cpu-pin
#   '';
# };
