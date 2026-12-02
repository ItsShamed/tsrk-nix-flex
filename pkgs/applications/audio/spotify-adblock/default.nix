# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  lib,
  rustPlatform,
  fetchFromGitHub,
  lndir,
  makeBinaryWrapper,
  spotify,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "spotify-adblock";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "abba23";
    repo = finalAttrs.pname;
    rev = "v${finalAttrs.version}";
    hash = "sha256-R1xM/a+EzFd3I94EVCphbW+M114x6CtIeCOi9Fd9tpc=";
  };

  patches = [
    ./patches/allow-login-fix.patch # https://github.com/abba23/spotify-adblock/pull/173
    ./patches/nix-packaging.patch
  ];

  postPatch = ''
    substituteAllInPlace src/lib.rs
  '';

  cargoHash = "sha256-gxGetdqaoJa/ZF1VnW6UXJyJfLBGZxZnyKpT/Qk/8Og=";

  nativeBuildInputs = [
    makeBinaryWrapper
    lndir
  ];

  postInstall = ''
    install -Dm644 config.toml $out/etc/spotify-adblock/config.toml

    lndir ${spotify} $out

    wrapProgram $out/bin/spotify \
      --suffix LD_PRELOAD : "$out/lib/libspotifyadblock.so"
  '';

  meta = with lib; {
    description = "Adblocker for Spotify. Patched with some bugs fixes and quality of life improvements.";
    longDescription = ''
      Included patches:
        - Allow domains used for logging in, signing up, and account modification: https://github.com/abba23/spotify-adblock/pull/173
    '';
    homepage = "https://github.com/abba23/spotify-adblock";
    license = licenses.gpl3Only;
    maintainers = [ ];
    mainProgram = "spotify";
    platforms = platforms.linux;
  };
})
