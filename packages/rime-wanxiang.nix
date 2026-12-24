{ stdenvNoCC, fetchurl, unzip, lib }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rime-wanxiang";
  version = "18.4.2";

  src = fetchurl {
    url = "https://github.com/amzxyz/rime-wanxiang/releases/download/v${finalAttrs.version}/rime-wanxiang-base.zip";
    hash = "sha256-NPT8uA8csKQ4HzYKsQ8iSSV3sAIfeUihRltaW23he4Q=";
  };

  nativeBuildInputs = [ unzip ];
  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    data="$out/share/rime-data"
    mkdir -p "$data"
    unzip -q "$src" -d "$data"
    mv "$data/default.yaml" "$data/wanxiang_suggested_default.yaml"

    runHook postInstall
  '';

  meta = {
    description = "Wanxiang Pinyin input schema and dictionaries for Rime (standard edition)";
    homepage = "https://github.com/amzxyz/rime-wanxiang";
    license = lib.licenses.cc-by-40;
    platforms = lib.platforms.all;
  };
})
