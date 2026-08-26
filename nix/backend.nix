{
  writeShellApplication,
  backendEnv,
  stdenvNoCC,
  backendTestEnv,
  ...
}: {
  backend = writeShellApplication {
    name = "backend";
    text = ''
      exec ${backendEnv}/bin/uvicorn \
      --app-dir ${../backend} \
      "$@" \
      app.main:app
    '';
  };

  test = stdenvNoCC.mkDerivation {
    name = "backend-tests";
    src = ../backend;

    nativeBuildInputs = [
      backendTestEnv
    ];

    dontConfigure = true;

    buildPhase = ''
      pytest
    '';

    installPhase = ''
      touch $out
    '';
  };
}
