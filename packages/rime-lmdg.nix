{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rime-lmdg";
  version = "20261208210910";

  # Official Wanxiang grammar model by amzxyz (CC BY 4.0):
  # https://github.com/amzxyz/RIME-LMDG/releases/tag/LTS
  # Versioned snapshot archive used for reproducible Nix builds:
  # https://github.com/OrdChaos/RIME-LMDG.snapshot
  src = fetchurl {
    url = "https://github.com/OrdChaos/RIME-LMDG.snapshot/releases/download/${finalAttrs.version}/wanxiang-lts-zh-hans.gram";
    hash = "sha256-ne6fkTXkbdlTz9TSM9Vm2DnyRHc4UD1gRyEbIxPvi/Y=";
  };

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/rime-data/wanxiang-lts-zh-hans.gram"

    runHook postInstall
  '';

  meta = {
    description = "Wanxiang Simplified Chinese grammar model (LMDG) by amzxyz for Rime";
    homepage = "https://github.com/amzxyz/RIME-LMDG";
    downloadPage = "https://github.com/amzxyz/RIME-LMDG/releases/tag/LTS";
    license = lib.licenses.cc-by-40;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    platforms = lib.platforms.all;
  };
})
