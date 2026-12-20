{
  stdenvNoCC,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  zlib,
  unzip,
}:

let
  version = "6.0.2";
in
{
  sdk = stdenvNoCC.mkDerivation {
    pname = "esp-idf";
    inherit version;
    src = fetchurl {
      url = "https://github.com/espressif/esp-idf/releases/download/v${version}/esp-idf-v${version}.zip";
      hash = "sha256-Lk8ylC4usIYLGturRm6JVod2UZdUyaXfRNygqe9r+uw=";
    };
    strictDeps = true;
    nativeBuildInputs = [ unzip ];
    unpackPhase = ''
      unzip -q "$src" -x '*/.git/*' '*/.git' '*/docs/*' '*/examples/*'
      cd esp-idf-v${version}
    '';
    installPhase = ''
      echo v${version} > version.txt
      mkdir -p "$out"
      cp -r . "$out/"
    '';
    dontFixup = true;
  };

  toolchain = stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "riscv32-esp-elf";
    version = "15.2.0_20251204";
    src = fetchurl {
      url = "https://github.com/espressif/crosstool-NG/releases/download/esp-${finalAttrs.version}/riscv32-esp-elf-${finalAttrs.version}-x86_64-linux-gnu.tar.xz";
      hash = "sha256-rOWq5q/pj3VJR74EPUAXPi4irOV3VLEaOUtyOO76Ac8=";
    };
    strictDeps = true;
    nativeBuildInputs = [ autoPatchelfHook ];
    buildInputs = [
      stdenv.cc.cc.lib
      zlib
    ];
    dontStrip = true;
    installPhase = ''
      mkdir -p "$out"
      cp -r . "$out/"
    '';
    meta.platforms = [ "x86_64-linux" ];
  });
}
