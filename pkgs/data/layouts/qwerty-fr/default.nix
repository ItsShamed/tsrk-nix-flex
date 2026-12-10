# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  lib,
  stdenv,
  zip,
  fetchFromGitHub,
  nix-update-script,
  callPackage,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qwerty-fr";
  version = "0.7.3+fa573b43";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "qwerty-fr";
    repo = "qwerty-fr";
    rev = "fa573b431ef2eeae0b705f38bd5601ac8ea06df6";
    hash = "sha256-iJn4PXxqtpk7QY92AAfk8WlwaVTjS+LFKDbPWPvqhhc=";
  };

  nativeBuildInputs = [ zip ];

  sourceRoot = "${finalAttrs.src.name}/linux";

  buildPhase = ''
    cd debian
    make PKG_NAME=tmp zip
  '';

  installPhase = ''
    mkdir -p $out/{,etc/X11}
    cp -vR tmp/usr/* $out/
    cp -vR tmp/etc/xkb $out/etc/X11
  '';

  passthru = {
    updateScript = nix-update-script { };
    xkeyboard-config = callPackage ./xkb.nix {
      qwerty-fr = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Qwerty keyboard layout with French accents";
    homepage = "https://github.com/qwerty-fr/qwerty-fr";
    changelog = "https://github.com/qwerty-fr/qwerty-fr/releases";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "qwerty-fr";
    platforms = lib.platforms.all;
  };
})
