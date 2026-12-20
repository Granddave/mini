{
  lib,
  stdenvNoCC,
  callPackage,
  cmake,
  ninja,
  git,
  board ? "ethernet",
  ui ? callPackage ./nix/ui.nix { },
}:

assert lib.elem board [
  "ethernet"
  "wifi"
];

let
  inherit (callPackage ./nix/esp-idf.nix { }) sdk toolchain;
  python = callPackage ./nix/python.nix { };
  components = callPackage ./nix/components.nix {
    inherit python;
    idfVersion = sdk.version;
  };
in
stdenvNoCC.mkDerivation {
  name = "jetkvm-mini-${board}";
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.intersection (lib.fileset.gitTracked ./.) (
      lib.fileset.unions [
        ./CMakeLists.txt
        ./dependencies.lock
        ./partitions.csv
        ./sdkconfig.defaults
        ./sdkconfig.ethernet.defaults
        ./sdkconfig.wifi.defaults
        ./cmake
        ./components
        ./main
        ./patches
        ./third_party
        ./tools/keyboard_layouts
        ./tools/mini_image.py
        ./tools/web_app
      ]
    );
  };

  strictDeps = true;
  nativeBuildInputs = [
    cmake
    ninja
    git
    python
    toolchain
  ];
  env = {
    ESP_IDF_VERSION = lib.versions.majorMinor sdk.version;
    IDF_VERSION = sdk.version;
    IDF_COMPONENT_CHECK_NEW_VERSION = "0";
    PYTHONHASHSEED = "0";
  };

  configurePhase = ''
    runHook preConfigure
    export HOME="$TMPDIR" IDF_PATH="$TMPDIR/esp-idf"
    cp -r ${sdk} "$IDF_PATH"
    cp -r ${components} managed_components
    chmod -R u+w "$IDF_PATH" managed_components

    printf '\nCONFIG_APP_REPRODUCIBLE_BUILD=y\n' >> sdkconfig.defaults
    configure() {
      cmake -S . -B build -G Ninja \
        -DPYTHON_DEPS_CHECKED=1 -DPYTHON="${python}/bin/python" \
        -DJETKVM_BOARD_VARIANT=${board} -DWEB_APP_DIST_DIR=${ui}
    }
    if ! configure 2>&1 | tee configure.log; then
      grep -q 'sdkconfig predates the TinyUSB MSC patch' configure.log || exit 1
      configure
    fi
    grep -qx '#define CONFIG_APP_REPRODUCIBLE_BUILD 1' build/config/sdkconfig.h
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    ninja -C build -j "$NIX_BUILD_CORES"
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    app=build/jetkvm-mini.bin
    info=$(python tools/mini_image.py "$app")
    read -r version sku <<< "$info"
    test -n "$version"
    test "$sku" = "jetkvm-mini-${if board == "wifi" then "wireless" else "ethernet"}"
    offset=$(awk '$2 == "jetkvm-mini.bin" {print $1}' build/flash_args)
    test -n "$offset"
    cmp -i "0:$((offset))" -n "$(stat -c %s "$app")" "$app" build/jetkvm-mini-full.bin
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out" build/jetkvm-mini{,-full}.bin
    runHook postInstall
  '';

  meta.platforms = [ "x86_64-linux" ];
}
