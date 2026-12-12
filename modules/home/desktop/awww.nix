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

    services.darkman = {
      darkModeScripts.awww = ''
        export AWWW_TRANSITION=top
        AWWW_SOCKET_PATH="$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY-awww-daemon.sock"
        MAX_ATTEMPTS=10
        attempt=0

        while (! [ -S "$AWWW_SOCKET_PATH" ]) && [ "$attempt" -lt "$MAX_ATTEMPTS" ]; do
            echo "Waiting for AWWW socket to appear... ($((MAX_ATTEMPTS - attempt)) attempts remaining)"
            sleep 1
            attempt="$((attempt + 1))"
        done

        if [ "$attempt" -ge "$MAX_ATTEMPTS" ]; then
            echo "AWWW socket did not appear at $AWWW_SOCKET_PATH" >&2
            exit 1
        fi

        ${lib.getExe awwwCfg.package} img ${cfg.backgrounds.dark}
      '';
      lightModeScripts.awww = ''
        export AWWW_TRANSITION=bottom
        AWWW_SOCKET_PATH="$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY-awww-daemon.socket"
        MAX_ATTEMPTS=10
        attempt=0

        while (! [ -S "$AWWW_SOCKET_PATH" ]) && [ "$attempt" -lt "$MAX_ATTEMPTS" ]; do
            echo "Waiting for AWWW socket to appear... ($((MAX_ATTEMPTS - attempt)) attempts remaining)"
            sleep 1
            attempt="$((attempt + 1))"
        done

        if [ "$attempt" -ge "$MAX_ATTEMPTS" ]; then
            echo "AWWW socket did not appear at $AWWW_SOCKET_PATH" >&2
            exit 1
        fi

        ${lib.getExe awwwCfg.package} img ${cfg.backgrounds.light}
      '';
    };
  };
}
