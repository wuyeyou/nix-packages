{
  lib,
  stdenv,
  fetchFromGitHub,
  gnu-efi,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "visor";
  version = "1.6.3";

  src = fetchFromGitHub {
    owner = "IO-ZetZor";
    repo = "Visor-BootManager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1v6ah1dKMGnCX+/vVZxON+bkfYlBaSV6lGm5CqJI9b8=";
  };

  hardeningDisable = [ "all" ];
  dontStrip = true;
  enableParallelBuilding = true;

  makeFlags = [
    "ARCH=x86_64"
    "GNU_EFI_INC=${lib.getDev gnu-efi}/include/efi"
    "GNU_EFI_LIB=${lib.getLib gnu-efi}/lib"
    "CRT0=${lib.getLib gnu-efi}/lib/crt0-efi-x86_64.o"
    "VISOR_VERSION=${finalAttrs.version}"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm644 visor_x64.efi "$out/share/visor/visor_x64.efi"
    install -m644 assets/logo.png "$out/share/visor/"
    install -Dm644 LICENSE "$out/share/licenses/visor/LICENSE"
    install -Dm644 -t "$out/share/visor/icons" assets/icons/*.png
    install -Dm644 assets/backgrounds/default.png "$out/share/visor/backgrounds/default.png"
    runHook postInstall
  '';

  meta = {
    description = "Graphical UEFI boot manager with Boot Loader Specification support";
    homepage = "https://github.com/IO-ZetZor/Visor-BootManager";
    license = lib.licenses.bsd2;
    platforms = [ "x86_64-linux" ];
  };
})
