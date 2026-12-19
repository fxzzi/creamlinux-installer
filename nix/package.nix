{
  lib,
  craneLib,
  piece-native,
  pkg-config,
  aws-lc,
  expat,
  fontconfig,
  freetype,
  zlib,
  libxkbcommon,
  libxcb,
  libx11,
  wayland,
  vulkan-loader,
  libGL,
}:
let
  # gpui loads these at runtime instead of linking them.
  runtimeLibs = [
    vulkan-loader
    wayland
    libGL
    libxkbcommon
    libx11
    libxcb
  ];

  commonArgs = {
    pname = "creamlinux";
    version = (lib.importTOML ../Cargo.toml).workspace.package.version;
    src = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../Cargo.toml
        ../Cargo.lock
        ../app
        ../crates
        ../packaging
      ];
    };

    # The app uses piece-native by path from ../placeholder/piece-native.
    postUnpack = ''
      mkdir placeholder
      cp -r ${piece-native} placeholder/piece-native
      chmod -R u+w placeholder
    '';
    # The Pro icons are private, this build uses the free ones.
    postPatch = ''
      substituteInPlace Cargo.toml --replace-fail '"pro-icons"' ""
    '';

    strictDeps = true;
    cargoExtraArgs = "--locked -p creamlinux";

    nativeBuildInputs = [ pkg-config ];
    buildInputs = [
      # rustls' crypto, linked against the system library instead of a vendored build.
      aws-lc
      expat
      fontconfig
      freetype
      zlib
      libxkbcommon
      libxcb
    ];
  };

  cargoArtifacts = craneLib.buildDepsOnly commonArgs;
in
craneLib.buildPackage (
  commonArgs
  // {
    inherit cargoArtifacts;
    # The core crate's tests too, not only the app's.
    cargoTestExtraArgs = "-p creamlinux-core";

    postInstall = ''
      install -Dm644 packaging/dev.tickbase.creamlinux.desktop -t $out/share/applications
      install -Dm644 packaging/creamlinux.png $out/share/icons/hicolor/256x256/apps/creamlinux.png
    '';

    postFixup = ''
      patchelf --add-rpath ${lib.makeLibraryPath runtimeLibs} $out/bin/creamlinux
    '';

    passthru = { inherit commonArgs cargoArtifacts runtimeLibs; };

    meta = {
      description = "Installs DLC unlockers into Steam games on Linux";
      homepage = "https://github.com/Novattz/creamlinux-installer";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
      mainProgram = "creamlinux";
    };
  }
)
