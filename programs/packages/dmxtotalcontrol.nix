{ pkgs, lib, ... }:

pkgs.stdenv.mkDerivation {
  pname = "dmxtotalcontrol";
  version = "1.1.2-unstable-2026-11-20";

  # Pin the full commit: the upstream main branch is under active development.
  src = builtins.fetchGit {
    url = "https://github.com/joseramos1999/DMXTotalControl.git";
    rev = "cfb6c869354ac1bd2751e2a03a871a2f612d0fea";
    ref = "main";
  };

  nativeBuildInputs = with pkgs; [
    cmake
    ninja
    pkg-config
    udevCheckHook
    qt6.wrapQtAppsHook
  ];

  buildInputs = (with pkgs; [
    udev
    alsa-lib
    ola
    libftdi1
    libusb1
    libsndfile
    fftw
  ]) ++ (with pkgs.qt6; [
    qtbase
    qtdeclarative
    qtmultimedia
    qtserialport
    qtsvg
    qttools
    qtwebsockets
    qt3d
  ]);

  cmakeFlags = [
    (lib.cmakeBool "qmlui" true)
    (lib.cmakeFeature "INSTALL_ROOT" (placeholder "out"))
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeBool "dtcui" true)
    (lib.cmakeBool "DEVEL" false)
  ];

  postPatch = ''
    patchShebangs .
    substituteInPlace variables.cmake \
      --replace-fail 'set(CMAKE_CXX_FLAGS "''${CMAKE_CXX_FLAGS} -Werror")' "" \
      --replace-fail 'set(INSTALLROOT "/usr")' 'set(INSTALLROOT "")' \
      --replace-fail 'unset(CMAKE_INSTALL_LIBDIR CACHE)' "" \
      --replace-fail 'unset(CMAKE_INSTALL_LIBDIR)' ""

    # Keep resources separate from QLC+ so both applications can be installed.
    substituteInPlace variables.cmake \
      --replace-fail 'set(DATADIR "share/qlcplus")' 'set(DATADIR "share/dmxtotalcontrol")'

    # The fork still installs QLC+'s Linux launchers and metadata.
    substituteInPlace platforms/linux/CMakeLists.txt \
      --replace-fail 'qlcplus5.desktop' 'dmxtotalcontrol.desktop' \
      --replace-fail 'org.qlcplus.QLCPlus5.appdata.xml' 'org.dmxtotalcontrol.DMXTotalControl.appdata.xml' \
      --replace-fail 'qlcplus.xml' 'dmxtotalcontrol.xml' \
      --replace-fail '../../resources/icons/png/qlcplus.png' '../../resources/icons/png/dmxtotalcontrol.png'
    cp resources/icons/png/qlcplus.png resources/icons/png/dmxtotalcontrol.png
    cp platforms/linux/qlcplus.xml platforms/linux/dmxtotalcontrol.xml
    cp platforms/linux/org.qlcplus.QLCPlus5.appdata.xml platforms/linux/org.dmxtotalcontrol.DMXTotalControl.appdata.xml
    substituteInPlace platforms/linux/org.dmxtotalcontrol.DMXTotalControl.appdata.xml \
      --replace 'org.qlcplus.QLCPlus5' 'org.dmxtotalcontrol.DMXTotalControl' \
      --replace 'qlcplus5.desktop' 'dmxtotalcontrol.desktop' \
      --replace 'Q Light Controller Plus' 'DMX Total Control'
    cat > platforms/linux/dmxtotalcontrol.desktop <<EOF
    [Desktop Entry]
    Type=Application
    Name=DMX Total Control
    Comment=DMX lighting control
    Exec=dmxtotalcontrol
    Icon=dmxtotalcontrol
    Terminal=false
    Categories=AudioVideo;Qt;
    EOF
  '';

  enableParallelBuilding = true;

  meta = {
    description = "DMX lighting controller based on the QLC+ engine";
    homepage = "https://github.com/joseramos1999/DMXTotalControl";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "dmxtotalcontrol";
  };
}
