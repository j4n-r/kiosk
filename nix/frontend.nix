{
  pkgs,
  pnpm,
  ...
}:
pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = "frontend";
  version = "0.0.1";
  src = ../frontend;

  nativeBuildInputs = [
    pkgs.nodejs
    pnpm
    pkgs.pnpmConfigHook
  ];
  pnpmDeps = pkgs.fetchPnpmDeps {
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
})
