{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation {
  pname = "harmonyos-sans";
  version = "0-unstable-2026-06-27";

  src = fetchurl {
    name = "HarmonyOS+Sans.zip";
    # Huawei CDN requires literal colons in the attachment path.
    url = "https://alliance-communityfile-drcn.dbankcdn.com/FileServer/getFile/cmtyManage/011/111/111/0000000000011111111.20260627152129.89276966309836366526585265125586:50001231000000:2800:A0161E048334FE0271F9F5ECBBD5070D17381C7846125F4D7109DBC7B532C715.zip?needInitFileName=true";
    hash = "sha256-VECj2TN4KO2nLjX0j7skaHO8om6JZE1DOosBuF5F74U=";
  };

  nativeBuildInputs = [ unzip ];

  # Huawei's ZIP uses a space in its top-level directory name.
  dontUnpack = true;
  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/fonts/truetype" "$out/share/doc/harmonyos-sans"
    unzip -j "$src" \
      "HarmonyOS Sans/HarmonyOS_Sans.ttf" \
      "HarmonyOS Sans/HarmonyOS_Sans_Italic.ttf" \
      "HarmonyOS Sans/HarmonyOS_Sans_SC.ttf" \
      "HarmonyOS Sans/HarmonyOS_Sans_TC.ttf" \
      "HarmonyOS Sans/HarmonyOS_Sans_Naskh_Arabic.ttf" \
      -d "$out/share/fonts/truetype"
    unzip -j "$src" "HarmonyOS Sans/LICENSE-update.txt" -d "$out/share/doc/harmonyos-sans"

    runHook postInstall
  '';

  preferLocalBuild = true;
  allowSubstitutes = false;
  meta = {
    description = "Official HarmonyOS Sans variable desktop fonts";
    homepage = "https://developer.huawei.com/consumer/cn/design/resource/";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
  };
}
