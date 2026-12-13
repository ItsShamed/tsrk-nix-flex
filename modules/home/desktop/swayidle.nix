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
  cfg = config.tsrk.swayidle;
in
{
  options = {
    tsrk.swayidle = {
      enable = lib.options.mkEnableOption "tsrk's swayidle configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    services.swayidle = {
      enable = lib.mkDefault true;
      events = {
        lock = "${lib.getExe' pkgs.procps "pidof"} hyprlock || ${lib.getExe config.programs.hyprlock.package}";
        before-sleep = "loginctl lock-session";
      };
      timeouts = [
        {
          timeout = 150;
          command = "${lib.meta.getExe pkgs.brightnessctl} -s 25%-";
          resumeCommand = "${lib.meta.getExe pkgs.brightnessctl} -r";
        }
        {
          timeout = 290;
          command = "${lib.getExe' pkgs.libnotify "notify-send"} -a swayidle 'Auto-lock notice' 'Computer will lock in 10 seconds'";
          resumeCommand = " ${lib.getExe' pkgs.libnotify "notify-send"} -a swayidle 'Auto-lock notice' 'Cancelled'";
        }
        {
          timeout = 300;
          command = "loginctl lock-session";
        }
        {
          timeout = 500;
          command = "hyprctl dispatch dpms off || niri msg action power-off-monitors || true";
          resumeCommand = "hyprctl dispatch dpms on || niri msg action power-on-monitors || true";
        }
      ];
    };

    systemd.user.services.swayidle = {
      Service = {
        Environment = lib.mkOverride 99 [
          "PATH=${config.home.profileDirectory}/bin:${
            lib.makeBinPath [
              pkgs.bash
              pkgs.coreutils
              pkgs.systemd
            ]
          }"
        ];
      };
    };
  };
}
