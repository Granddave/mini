{
  runCommand,
  cacert,
  python,
  idfVersion,
}:

let
  lock = ../dependencies.lock;
  lockHash = builtins.substring 0 12 (builtins.hashFile "sha256" lock);
in
runCommand "jetkvm-components-${lockHash}"
  {
    nativeBuildInputs = [
      python
      cacert
    ];
    outputHashMode = "recursive";
    outputHash = "sha256-DuPr02/e7zJCtk8yDKEk0596lYLxViWZCeTZpxqaUQc=";
  }
  ''
    export HOME=$TMPDIR IDF_TARGET=esp32p4 IDF_VERSION=${idfVersion}
    python - <<'PY'
    import os
    from idf_component_tools.build_system_tools import build_name
    from idf_component_tools.lock.manager import LockManager
    from idf_component_tools.sources.fetcher import ComponentFetcher

    for component in LockManager("${lock}").load().dependencies:
        if component.source.downloadable:
            print(component.name, component.version, flush=True)
            ComponentFetcher(component, os.path.join(os.environ["out"], build_name(component.name))).download()
    PY
  ''
