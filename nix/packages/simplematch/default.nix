{
  lib,
  fetchFromGitHub,
  python3Packages,
}:
python3Packages.buildPythonPackage (finalAttrs: {
  pname = "simplematch";
  version = "1.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tfeldmann";
    repo = "simplematch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ONB6G5peAy0Ov84H4Z4aXO7rXlKohN4wyAP8Tv/rpTw=";
  };

  build-system = with python3Packages; [
    poetry-core
  ];

  pythonImportsCheck = [
    "simplematch"
  ];

  meta = {
    description = "Minimal, super readable string pattern matching for python";
    homepage = "https://github.com/tfeldmann/simplematch";
    changelog = "https://github.com/tfeldmann/simplematch/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
  };
})
