{
  craneLib,
  creamlinux,
}:
let
  inherit (creamlinux.passthru) commonArgs cargoArtifacts;
  # The whole workspace, not only the app.
  args = commonArgs // {
    inherit cargoArtifacts;
    cargoExtraArgs = "--locked --workspace";
  };
in
{
  inherit creamlinux;
  clippy = craneLib.cargoClippy (
    args // { cargoClippyExtraArgs = "--all-targets -- --deny warnings"; }
  );
  fmt = craneLib.cargoFmt {
    inherit (commonArgs)
      pname
      version
      src
      postUnpack
      ;
  };
}
