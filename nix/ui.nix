{
  lib,
  buildNpmPackage,
  nodejs_22,
}:

buildNpmPackage {
  name = "jetkvm-mini-ui";
  src = lib.fileset.toSource {
    root = ../frontend;
    fileset = lib.fileset.intersection (lib.fileset.gitTracked ../.) (
      lib.fileset.unions [
        ../frontend/jetkvm-ui
        ../frontend/internal/logging/sse.html
      ]
    );
  };
  sourceRoot = "source/jetkvm-ui";
  nodejs = nodejs_22;
  npmDepsHash = "sha256-WH9ExHkw5QJLblcBMOBi5j47dgj2WfcvtchZLj0USzw=";
  env.HUSKY = "0";
  npmBuildScript = "build:device";
  npmBuildFlags = [
    "--"
    "--outDir"
    "dist-p4"
  ];
  installPhase = ''
    runHook preInstall
    cp -r dist-p4 "$out"
    runHook postInstall
  '';
}
