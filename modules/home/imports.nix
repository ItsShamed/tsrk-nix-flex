# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

[
  ./desktop/awww.nix
  ./desktop/darkman.nix
  ./desktop/dunst.nix
  ./desktop/fcitx5.nix
  ./desktop/eww
  ./desktop/flameshot.nix
  ./desktop/gammastep.nix
  { path = ./desktop/gtk.nix; }
  { path = ./desktop/hyprland.nix; }
  ./desktop/hyprlock.nix
  { path = ./desktop/i3.nix; }
  ./desktop/kitty.nix
  ./desktop/mpd.nix
  ./desktop/mopidy.nix
  { path = ./desktop/niri; }
  { path = ./desktop/pano-scrobbler.nix; }
  ./desktop/picom.nix
  { path = ./desktop/polybar.nix; }
  { path = ./desktop/rofi.nix; }
  ./desktop/screenkey.nix
  ./desktop/swayidle.nix
  ./desktop/syshud.nix
  ./desktop/thunderbird.nix
  ./desktop/xdg.nix
  ./desktop/xsettingsd.nix
  ./desktop/waybar
  ./epita
  { path = ./git; }
  ./gpg.nix
  ./meta/external-packages.nix
  { path = ./nvim; }
  { path = ./packages; }
  { path = ./shell; }
  ./ssh.nix
  ./systemd/session-targets.nix
]
