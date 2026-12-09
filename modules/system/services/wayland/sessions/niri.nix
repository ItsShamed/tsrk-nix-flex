# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.tsrk.niri;
in
{
  options = {
    tsrk.niri = {
      enable = lib.options.mkEnableOption "niri as a window manager";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.niri = {
      enable = lib.mkDefault true;
      useNautilus = lib.mkDefault false;
    };

    environment.systemPackages = with pkgs; [ xwayland-satellite ];
  };
}
