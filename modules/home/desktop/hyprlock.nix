# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  config,
  lib,
  ...
}:

let
  cfg = config.tsrk.hyprlock;
in
{
  options = {
    tsrk.hyprlock = {
      enable = lib.options.mkEnableOption "tsrk's Hyprlock configuration";
      background = lib.options.mkOption {
        description = "Image to use as the lockscreen background";
        type = lib.types.path;
        default = ./files/tehfire.png;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    programs.hyprlock = {
      enable = lib.mkDefault true;
      settings = {
        general = {
          ignore_empty_input = true;
        };

        background.path = "${cfg.background}";

        shape = {
          color = "rgba(0, 0, 0, 0.75)";
          rounding = 0;
          size = "350, 110";
          position = "30, 30";
          halign = "bottom";
          valign = "left";
        };

        label = [
          {
            text = "cmd[update:500] date +'%H:%M:%S'";
            font_size = 24;
            font_family = "$font";

            position = "50, 87";
            halign = "left";
            valign = "bottom";
          }
          {
            text = "cmd[update:60000] date +'%A, %d %B %Y'";
            font_size = 14;
            font_family = "$font";

            position = "50, 63";
            halign = "bottom";
            valign = "left";
          }
        ];

        input-field = {
          position = "30, 30";
          size = "350, 33";
          rounding = 0;
          outline_thickness = 0;
          fade_on_empty = 0;
          dots_center = false;
          halign = "left";
          fail_color = "rgba(00000000)";
          check_color = "rgba(00000000)";
          valign = "bottom";
          outer_color = "rgba(00000000)";
          inner_color = "rgba(00000000)";
          font_color = "rgba(ffffffff)";
          placeholder_text = "Type password to unlock...";
        };
      };
    };
  };
}
