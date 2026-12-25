{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "mihomo";
  version = "1.19.36";

  src = fetchurl {
    url = "https://github.com/MetaCubeX/mihomo/releases/download/v${finalAttrs.version}/mihomo-linux-amd64-v${finalAttrs.version}.gz";
    hash = "sha256-BbPWDM/YKM5i9bcOHiTxW45M2jEuR5XYJ3XtPODA/88=";
  };

  dontUnpack = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    gzip -dc "$src" > "$out/bin/mihomo"
    chmod 0755 "$out/bin/mihomo"

    runHook postInstall
  '';

  meta = {
    description = "Rule-based tunnel in Go (official x86-64-v3 release binary)";
    homepage = "https://github.com/MetaCubeX/mihomo";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "mihomo";
  };
})
