# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  ### AUDIO
  spotify-adblock = ./applications/audio/spotify-adblock;
  pano-scrobbler-bin = ./applications/audio/pano-scrobbler-bin;
  apricot = ./applications/audio/apricot;
  extrabold = ./applications/audio/extrabold;
  fluctus = ./applications/audio/fluctus;
  regency = ./applications/audio/regency;
  splicedd = ./applications/audio/splicedd;

  ### Productivity
  notion-app = ./applications/productivity/notion-app;

  ### INSTANT MESSAGING
  chatterino7 = ./applications/networking/instant-messengers/chatterino7;

  ### DEVELOPMENT
  realm-studio = ./development/misc/realm-studio;
  vunit-hdl = ./development/testing-frameworks/vunit-hdl;

  ## Editors
  stm32cubeide = ./development/editors/stm32cubeide;

  ## Compilers
  aarch64-none-elf-gnu = ./development/compilers/aarch64-none-elf-gnu;

  ### GAMES
  doukutsu-rs = ./games/doukutsu-rs;
  paladium-launcher = ./games/paladium-launcher;
  rewind = ./games/rewind;
  xivlauncher-rb = ./games/xivlauncher-rb;

  ### MISC
  polybar-mpris = ./applications/misc/polybar-mpris;
  tokyonight-extras = ./misc/tokyonight-extras;
  workspaceone-intelligent-hub = ./misc/workspace-one-intelligent-hub;

  ### FONTS
  dsfr-marianne = ./data/fonts/dsfr-marianne;
  spectral-font = ./data/fonts/spectral-font;

  ### THEMES
  sddm-slice-theme = {
    path = ./data/themes/sddm-slice-theme;
    callPackage = _self: super: super.qt6Packages.callPackage;
  };
  hyperfluent-grub-theme = ./data/themes/hyperfluent-grub-theme;

  rofi-themes-collection = ./data/themes/rofi-themes-collection;

  modern-minimal-ui-sounds = ./data/themes/modern-minimal-ui-sounds;
}
