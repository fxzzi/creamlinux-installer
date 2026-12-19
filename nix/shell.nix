{
  lib,
  craneLib,
  creamlinux,
  rust-analyzer,
}:
craneLib.devShell {
  inputsFrom = [ creamlinux ];
  packages = [ rust-analyzer ];
  # gpui loads these at runtime instead of linking them.
  LD_LIBRARY_PATH = lib.makeLibraryPath creamlinux.passthru.runtimeLibs;
}
