{
  mixing-station,
  copyDesktopItems,
  unzip,
  makeDesktopItem,
  fetchzip,
}:
mixing-station.overrideAttrs (
  final: prev: {
    nativeBuildInputs = prev.nativeBuildInputs ++ [
      copyDesktopItems
      unzip
    ];
    desktopItems = [
      (makeDesktopItem {
        name = "mixing-station";
        desktopName = "Mixing Station";
        comment = "Remote control for digital audio mixers";
        exec = "mixing-station";
        icon = "mixing-station";
        categories = [
          "AudioVideo"
          "Audio"
          "Mixer"
        ];
      })
    ];
    postInstall = ''
      mkdir -p "$out/share/pixmaps"
      unzip -p mixing-station-desktop.jar html/favicon.png > "$out/share/pixmaps/mixing-station.png"
    '';
    # The upstream 3.3.0 archive no longer matches the nixpkgs hash.
    version = "3.3.1";
    src = fetchzip {
      name = "mixing-station-pc-${final.version}.zip";
      url = "https://mixingstation.app/backend/api/web/download/archive/mixing-station-pc/update/${final.version}";
      extension = "zip";
      stripRoot = false;
      hash = "sha256-ltx5JgMBmdBCBzNTrrBwMBQTTtlOKruA4/kU6g+PRQI=";
    };
  }
)
