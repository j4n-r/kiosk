{
  stdenv,
  nodejs,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm,
  ...
}:
rec {
  frontend = stdenv.mkDerivation (finalAttrs: {
    pname = "frontend";
    version = "0.0.1";
    src = ../frontend;

    nativeBuildInputs = [
      nodejs
      pnpm
      pnpmConfigHook
    ];
    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      inherit pnpm;
      fetcherVersion = 4;
      hash = "sha256-4QT4UKw0sKNaXJJdUsHfgB45KjlOv0KUeUaT2Y1i4DA=";
    };
    buildPhase = ''
      pnpm build
    '';
    installPhase = ''
      mkdir -p "$out"
      cp -r dist/. "$out/"
    '';
  });
  test = frontend.overrideAttrs {
    buildPhase = ''
      runHook preBuild
      pnpm test
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      touch "$out"
      runHook postInstall
    '';
  };

}
