# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{ self, ... }:

{ lib, ... }:

{
  key = ./graphical-wayland.nix;

  imports = [
    self.nixosModules.profile-graphical-base
    self.nixosModules.hyprland
    self.nixosModules.niri
  ];

  tsrk.hyprland.enable = lib.mkDefault true;
  tsrk.niri.enable = lib.mkDefault true;
}
