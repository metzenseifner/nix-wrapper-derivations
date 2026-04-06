{ pkgs, ... }:
let
  pyPkgs = pkgs.python3Packages;
in
pkgs.writers.writePython3Bin "log-prefix"
  {
    libraries = with pyPkgs; [
      subprocess
      sys
      datetime
      os
    ];
  }
  ''
    import subprocess, sys, datetime, os
    tag = os.environ.get("LOG_TAG", "proc")
    proc = subprocess.Popen(
        sys.argv[1:],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True
    )
    for line in proc.stdout:
        ts = datetime.datetime.now().isoformat(timespec="milliseconds")
        sys.stdout.write(f"[{ts}] [{tag}] {line}")
        sys.stdout.flush()
    sys.exit(proc.wait())
  ''
