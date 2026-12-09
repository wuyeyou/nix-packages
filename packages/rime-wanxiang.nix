{ stdenvNoCC, fetchurl, unzip, lib }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rime-wanxiang";
  version = "18.2.4";

  src = fetchurl {
    url = "https://github.com/amzxyz/rime-wanxiang/releases/download/v${finalAttrs.version}/rime-wanxiang-base.zip";
    hash = "sha256-piwsWA00PGeaCHHIQf5/664sqmEs3r6O+1U6/g3QBY0=";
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
