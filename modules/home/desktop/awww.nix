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
  cfg = config.tsrk.awww;
  awwwCfg = config.services.awww;
in
{
  options = {
    tsrk.awww = {
      enable = lib.mkEnableOption "tsrk's awww configuration";
      backgrounds = {
        default = lib.options.mkOption {
          description = "Image to use as the default backgroud (when Darkman is disabled)";
          type = lib.types.path;
          default = ./files/bg-no-logo.png;
        };
        light = lib.options.mkOption {
          description = "Image to use as a light-theme background (needs Darkman)";
          type = lib.types.path;
          default = ./files/torekka.png;
        };
        dark = lib.options.mkOption {
          description = "Image to use as a dark-themed background (needs Darkman)";
          type = lib.types.path;
          default = ./files/bg-no-logo.png;
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.awww.enable = lib.mkDefault true;

    systemd.user.services.awww.Service.ExecStartPost = lib.escapeShellArgs [
      (lib.getExe awwwCfg.package)
      "img"
      cfg.backgrounds.default
    ];

    systemd.user.services.darkman = {
      Unit = {
        After = [ "awww.service" ];
      };
    };

    services.darkman = {
      darkModeScripts.awww = ''
        export AWWW_TRANSITION=bottom
        ${lib.getExe awwwCfg.package} img ${cfg.backgrounds.dark}
      '';
      lightModeScripts.awww = ''
        export AWWW_TRANSITION=top
        ${lib.getExe awwwCfg.package} img ${cfg.backgrounds.light}
      '';
    };
  };
}
