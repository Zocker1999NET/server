{
  lib,
  fetchFromGitHub,
  python3Packages,
  simplematch,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "organize";
  version = "3.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tfeldmann";
    repo = "organize";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TKBztUctAYM7/43ep/UxDm53CVtKezEODzFIc981VO4=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    arrow
    docopt-ng
    docx2txt
    exifread
    jinja2
    natsort
    pdfminer-six
    platformdirs
    pydantic
    pyyaml
    rich
    send2trash
    simplematch
  ];

  # `macos-tags` (darwin-only dep of organize) is not packaged in nixpkgs
  # and only used by the darwin-specific `macos_tags` filter, so it is
  # dropped for our linux targets.

  pythonImportsCheck = [
    "organize"
  ];

  meta = {
    description = "The file management automation tool";
    homepage = "https://github.com/tfeldmann/organize";
    changelog = "https://github.com/tfeldmann/organize/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "organize";
  };
})
