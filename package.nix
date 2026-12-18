{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  binutils,
  autoPatchelfHook,
  gsettings-desktop-schemas,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libGL,
  libxkbcommon,
  mesa,
  nspr,
  nss,
  pango,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxcb,
  libxshmfence,
  libxkbfile,
  libsecret,
  libnotify,
  musl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "cursor";
  version = "3.35.11";

  src = fetchurl {
    url = "https://downloads.cursor.com/production/5f33098fd15d430a926ed47b4670d4ee2d1ee805/linux/x64/deb/amd64/deb/cursor_3.35.11_amd64.deb";
    hash = "sha256-mpp500m9PIhRoP7oyXI+LY50ZaZ8z1+gfSaWHjxVFjY=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    binutils
  ];

  dontWrapGApps = true;

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libGL
    libxkbcommon
    mesa
    nspr
    nss
    pango
    libsecret
    libnotify
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxcb
    libxshmfence
    libxkbfile
    musl # libc.musl-x86_64.so.1 for bundled *-linux-x64-musl Node addon
  ];

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack
    ar x $src
    tar --no-same-owner --no-same-permissions -xf data.tar.*
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/cursor $out/bin $out/share

    # Copy application files (new structure: usr/share/cursor/)
    cp -r usr/share/cursor/* $out/lib/cursor/

    # Copy other share files (applications, pixmaps, mime, etc.)
    cp -r usr/share/applications $out/share/ || true
    cp -r usr/share/pixmaps $out/share/ || true
    cp -r usr/share/mime $out/share/ || true
    cp -r usr/share/bash-completion $out/share/ || true
    cp -r usr/share/zsh $out/share/ || true

    # Create wrapper script
    cat > $out/bin/cursor << 'WRAPPER'
#!/usr/bin/env bash
export LD_LIBRARY_PATH="LIBPATH''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export XDG_DATA_DIRS="DATAPATH''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"

# Editor probes need the bundled CLI. The Electron binary opens a window.
if [[ $# == 1 && ( "$1" == --version || "$1" == -v ) ]]; then
  exec CURSORROOT/bin/cursor "$@"
fi

# Wayland support - only add flags if running on Wayland
WAYLAND_FLAGS=""
if [[ -n "$NIXOS_OZONE_WL" && -n "$WAYLAND_DISPLAY" ]]; then
  WAYLAND_FLAGS="--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true"
fi

exec CURSORROOT/cursor $WAYLAND_FLAGS "$@"
WRAPPER

    # Substitute paths in wrapper
    substituteInPlace $out/bin/cursor \
      --replace-fail "LIBPATH" "${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --replace-fail "DATAPATH" "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}:${gtk3}/share/gsettings-schemas/${gtk3.name}" \
      --replace-fail "CURSORROOT" "$out/lib/cursor"
    chmod +x $out/bin/cursor
    ln -s cursor $out/bin/grok-build

    # Fix desktop file - remove %F to prevent spurious file arguments
    substituteInPlace $out/share/applications/cursor.desktop \
      --replace-fail "Exec=/usr/share/cursor/cursor %F" "Exec=$out/bin/cursor" \
      --replace-fail "Exec=/usr/share/cursor/cursor --new-window %F" "Exec=$out/bin/cursor --new-window" \
      --replace-fail "Icon=co.anysphere.cursor" "Icon=$out/share/pixmaps/co.anysphere.cursor.png"

    # Fix URL handler desktop file
    substituteInPlace $out/share/applications/cursor-url-handler.desktop \
      --replace-quiet "Name=Cursor - URL Handler" "Name=Grok Build - URL Handler" \
      --replace-fail "Exec=/usr/share/cursor/cursor" "Exec=$out/bin/cursor" \
      --replace-fail "Icon=co.anysphere.cursor" "Icon=$out/share/pixmaps/co.anysphere.cursor.png" || true

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    # Editor discovery must work without a running display server.
    unset DISPLAY WAYLAND_DISPLAY
    for command in cursor grok-build; do
      for flag in --version -v; do
        echo "Checking $command $flag"
        output=$(timeout 10 "$out/bin/$command" "$flag")
        read -r reportedVersion <<< "$output"
        if [[ "$reportedVersion" != "$version" ]]; then
          echo "Expected $version from $command $flag, got '$reportedVersion'" >&2
          exit 1
        fi
      done
    done

    runHook postInstallCheck
  '';

  meta = {
    description = "Grok Build desktop editor (formerly Cursor)";
    homepage = "https://grok.com/product/build";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "grok-build";
  };
})
