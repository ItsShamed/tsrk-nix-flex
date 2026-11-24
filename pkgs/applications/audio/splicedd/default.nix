# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  rustPlatform,
  fetchYarnDeps,
  fetchFromGitHub,
  cargo-tauri,
  glib-networking,
  gst_all_1,
  nodejs,
  yarnConfigHook,
  openssl,
  pkg-config,
  webkitgtk_4_1,
  wrapGAppsHook4,
  nix-update-script,
  makeDesktopItem,
  copyDesktopItems,
  imagemagick,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "splicedd";
  version = "2.2.1";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "ascpixi";
    repo = "splicedd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4Ovr9CrYp2ZEljbp3yGBOBsHjitfyXPNLu/9zgNa+Tc=";
  };

  cargoHash = "sha256-2FB0J8KNAz8uGh9ptHv7OYEnVHglhdoQP20td7HFw74=";

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = finalAttrs.src + "/yarn.lock";
    hash = "sha256-E4n6/9gv150cB0Fq/YsIaGsdmRy3rIie19meuVBW1ks=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    yarnConfigHook
    pkg-config
    copyDesktopItems
    imagemagick
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    openssl
    webkitgtk_4_1
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "splicedd";
      desktopName = "splicedd";
      exec = "splicedd %U";
      icon = "splicedd";
      type = "Application";
      categories = [
        "Audio"
        "AudioVideo"
      ];
    })
  ];

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  passthru.updateScript = nix-update-script { };

  postInstall = ''
    for size in 8 16; do
        esize="''${size}x''${size}"
        icon_dir="$out/share/icons/hicolor/$esize/apps"
        mkdir -p $icon_dir
        magick -background transparent ./etc/icon/icon-small.svg -resize "$esize" "$icon_dir/splicedd.png"
    done

    for size in 64 512; do
        esize="''${size}x''${size}"
        icon_dir="$out/share/icons/hicolor/$esize/apps"
        mkdir -p $icon_dir
        magick -background transparent ./etc/icon/icon.svg -resize "$esize" "$icon_dir/splicedd.png"
    done
  '';

  meta = {
    description = "A custom frontend for the Splice sample library";
    homepage = "https://github.com/ascpixi/splicedd";
    changelog = "https://github.com/ascpixi/splicedd/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "splicedd";
    platforms = lib.platforms.all;
  };
})
