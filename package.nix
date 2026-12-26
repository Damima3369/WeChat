{
  appimageTools,
  buildFHSEnv,
  fetchurl,
  stdenv,
  stdenvNoCC,
  makeDesktopItem,
  writeShellScript,
}:

let
  pname = "wechat";
  version = "4.1.13.29"; # UPDATE_VERSION

  sources = {
    x86_64-linux = {
      url = "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_x86_64.AppImage"; # UPDATE_URL_X86
      hash = "sha256-ZbFSuutgutjU8bjlq/gAse/WHkKUUh1pQFgQFos/wsM="; # UPDATE_HASH_X86
    };
  };

  system = stdenv.hostPlatform.system;
  selectedSource =
    sources.${system} or (throw "Архитектура ${system} не поддерживается этим пакетом");

  src = fetchurl {
    url = selectedSource.url;
    hash = selectedSource.hash;
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  wechatPayload = stdenvNoCC.mkDerivation {
    pname = "${pname}-payload";
    inherit version;
    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;

    installPhase = ''
      mkdir -p "$TMPDIR/payload" "$out/opt" "$out/share/icons/hicolor/256x256/apps"
      tar -xf "${appimageContents}/wechat-payload.tar" -C "$TMPDIR/payload"

      WECHAT_BIN="$(find "$TMPDIR/payload" -maxdepth 3 \( -type f -o -type l \) -name wechat -executable | head -n1)"
      if [ -z "$WECHAT_BIN" ]; then
        echo "Не найден исполняемый файл wechat внутри wechat-payload.tar" >&2
        exit 1
      fi

      cp -a "$(dirname "$WECHAT_BIN")" "$out/opt/wechat"
      cp -L "${appimageContents}/wechat.png" "$out/share/icons/hicolor/256x256/apps/${pname}.png"
    '';
  };

  desktopItem = makeDesktopItem {
    name = pname;
    exec = "${pname} %U";
    icon = pname;
    comment = "WeChat Desktop";
    desktopName = "WeChat";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    startupWMClass = "wechat";
  };

  runScript = writeShellScript "wechat-run" ''
    unset LC_ALL
    export LC_NUMERIC="C"
    export LANG="en_US.UTF-8"
    # Если на Wayland проявятся проблемы с масштабированием/рендерингом, раскомментируй:
    # unset NIXOS_OZONE_WL
    # unset WAYLAND_DISPLAY
    # export QT_QPA_PLATFORM="xcb"

    export APPDIR="${wechatPayload}/opt/wechat"
    export PATH="${wechatPayload}/opt/wechat:$PATH"
    exec "${wechatPayload}/opt/wechat/wechat" "$@"
  '';
in
buildFHSEnv {
  inherit pname version;

  targetPkgs =
    pkgs: with pkgs; [
      stdenv.cc.cc.lib
      libGL
      libgbm
      mesa
      libdrm
      vulkan-loader
      libva
      libepoxy
      alsa-lib
      libpulseaudio
      pipewire
      nss
      nspr
      openssl
      cups
      krb5
      libcap
      expat
      zlib
      bzip2
      xz
      zstd
      glib
      gtk3
      pango
      cairo
      gdk-pixbuf
      dbus
      at-spi2-atk
      at-spi2-core
      fontconfig
      freetype
      libnotify
      libsecret
      xdg-utils
      util-linux
      udev
      pciutils
      wayland
      libxkbcommon
      (pkgs.xkeyboard-config or pkgs.xkeyboard_config)
      (pkgs.libxkbfile or pkgs.xorg.libxkbfile)
      libx11
      libxcb
      libxcb-util
      libxcb-wm
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      libxcb-cursor
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxrender
      libxtst
      libxi
      libxcursor
      libxshmfence
      libxinerama
      libxscrnsaver
      libsm
      libice
    ];

  inherit runScript;

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    cp ${desktopItem}/share/applications/* $out/share/applications/

    mkdir -p $out/share/icons/hicolor/256x256/apps
    cp ${wechatPayload}/share/icons/hicolor/256x256/apps/${pname}.png \
      $out/share/icons/hicolor/256x256/apps/${pname}.png
  '';

  meta = {
    description = "WeChat Desktop for Linux (official AppImage)";
    homepage = "https://linux.weixin.qq.com/";
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
