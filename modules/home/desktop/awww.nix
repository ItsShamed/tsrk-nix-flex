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
        MAX_ATTEMPTS=10
        attempt=0

        get_first_display() {
            maybe_wayland_display="$(find $XDG_RUNTIME_DIR \
                -maxdepth 1 \
                -type s \
                -name 'wayland-*' \
                \! -name 'wayland-*-awww-daemon.sock')"
            [ -n "$maybe_wayland_display" ] && export WAYLAND_DISPLAY="$maybe_wayland_display"
        }

        check_wayland() {
            [ -n "$WAYLAND_DISPLAY" ] || get_first_display
        }

        do_awww() {
            ${lib.getExe awwwCfg.package} img ${cfg.backgrounds.dark}
        }

        while (! check_wayland) && [ "$attempt" -lt "$MAX_ATTEMPTS" ]; do
            echo "Waiting for Wayland Display... ($((MAX_ATTEMPTS - attempt)) attempts remaining)" >&2
            sleep 1
            attempt="$((attempt + 1))"
        done

        while (! do_awww) && [ "$attempt" -lt "$MAX_ATTEMPTS" ]; do
            echo "Failed to set AWWW wallpaper, retrying... ($((MAX_ATTEMPTS - attempt)) attempts remaining)" >&2
            sleep 1
            attempt="$((attempt + 1))"
        done

        if [ "$attempt" -ge "$MAX_ATTEMPTS" ]; then
            echo "Failed to set AWWW, wallpaper" >&2
            exit 1
        fi
      '';
      lightModeScripts.awww = ''
        export AWWW_TRANSITION=bottom
        MAX_ATTEMPTS=10
        attempt=0

        get_first_display() {
            maybe_wayland_display="$(find $XDG_RUNTIME_DIR \
                -maxdepth 1 \
                -type s \
                -name 'wayland-*' \
                \! -name 'wayland-*-awww-daemon.sock')"
            [ -n "$maybe_wayland_display" ] && export WAYLAND_DISPLAY="$maybe_wayland_display"
        }

        check_wayland() {
            [ -n "$WAYLAND_DISPLAY" ] || get_first_display
        }

        do_awww() {
            ${lib.getExe awwwCfg.package} img ${cfg.backgrounds.light}
        }

        while (! check_wayland) && [ "$attempt" -lt "$MAX_ATTEMPTS" ]; do
            echo "Waiting for Wayland Display... ($((MAX_ATTEMPTS - attempt)) attempts remaining)" >&2
            sleep 1
            attempt="$((attempt + 1))"
        done

        while (! do_awww) && [ "$attempt" -lt "$MAX_ATTEMPTS" ]; do
            echo "Failed to set AWWW wallpaper, retrying... ($((MAX_ATTEMPTS - attempt)) attempts remaining)" >&2
            sleep 1
            attempt="$((attempt + 1))"
        done

        if [ "$attempt" -ge "$MAX_ATTEMPTS" ]; then
            echo "Failed to set AWWW, wallpaper" >&2
            exit 1
        fi
      '';
    };
  };
}
