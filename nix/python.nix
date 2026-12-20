{
  python3,
  esptool,
  fetchPypi,
}:

python3.withPackages (
  ps:
  let
    wheel =
      pname: version: hash: dependencies:
      ps.buildPythonPackage {
        inherit pname version dependencies;
        format = "wheel";
        src = fetchPypi {
          inherit pname version hash;
          format = "wheel";
          dist = "py3";
          python = "py3";
        };
      };
  in
  with ps;
  [
    (toPythonModule esptool)
    esp-idf-size
    pyelftools
    pyparsing
    construct
    packaging
    (wheel "esp_idf_kconfig" "3.15.0" "sha256-Nje29Vhhz6ZmRpbK8XlF7b/cXaHYqog51J/Tqib6bA0=" [
      esp-pylib
      pyparsing
      textual
    ])
    (wheel "idf_component_manager" "3.1.3" "sha256-mZsQ5RiJXvh7lZrWTzq9zkExo8/sLoIMfsbr9uo7v08=" [
      esp-pylib
      jsonref
      pathvalidate
      psutil
      pydantic
      pydantic-core
      pydantic-settings
      pyparsing
      requests
      requests-file
      requests-toolbelt
      rich
      rich-click
      ruamel-yaml
      truststore
    ])
  ]
)
