# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{ self, ... }:

{
  config,
  lib,
  nixosConfig ? { },
  pkgs,
  ...
}:

let
  cfg = config.tsrk.niri;
  launch = pkgs.writeShellScript "tsrk-launch" ''
    if command -v uwsm >/dev/null; then
        # Assuming that UWSM being available -> all relevant slices are
        # available
        exec uwsm app -- "$@"
    fi

    exec "$@"
  '';

  menu = pkgs.writeShellScript "menu-wrapper" ''
    echo "Supplied menu:" "$@"

    menu="$(basename "$1")"

    if [ "$#" -lt 1 ]; then
      exit 1;
    fi

    if [ "$menu" = "rofi" ]; then
      if command -v uwsm >/dev/null; then
        exec "$@" -run-command 'uwsm app -- {cmd}'
      else
        exec "$@"
      fi
      exit
    fi

    if [ "$menu" = "bemenu-run" ]; then
      if command -v uwsm >/dev/null; then
        exec uwsm app -- "$("$@" --no-exec)"
      else
        exec "$@"
      fi
    fi

    if [ "$menu" = "fuzzel" ]; then
      if command -v uwsm >/dev/null; then
        exec "$@" --launch-prefix='uwsm app -- '
      else
        exec "$@"
      fi
    fi

    if [ "$menu" = "tofi-drun" ] && [ "$#" -eq 1 ]; then
      if command -v uwsm >/dev/null; then
        exec uwsm app -- "$("$@")"
      else
        exec "$@"
      fi
    fi
  '';
in
{
  imports = with self.homeManagerModules; [ session-targets ];

  options = {
    tsrk.niri = {
      enable = lib.mkEnableOption "tsrk's Niri configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    tsrk.sessionTargets.enable = lib.mkDefault true;

    wayland.windowManager.niri = {
      # Systemd package should be installed in system-wide configuration
      systemd.enable = !(nixosConfig.programs.niri.enable or false);
      extraConfig = lib.mkBefore ''include "${./static-config.kdl}"'';
      settings = {
        binds = {
          "Mod+Enter" = {
            _props.hotkey-overlay-title = "Open Terminal: kitty";
            spawn = [
              "${launch}"
              "${lib.getExe config.programs.kitty.package}"
            ];
          };

          "Mod+D" = {
            _props.hotkey-overlay-title = "Launch a program";
            spawn = [
              "${menu}"
              (
                if config.programs.rofi.enable then
                  "rofi -show drun"
                else
                  "${lib.getExe' pkgs.bemenu "bemenu-run"}"
              )
            ];
          };
        };
      };
    };

    # HACK: This allows us to let Home-Manager do the file generation for us and
    # we just have to change the target to make it a drop in, uryu :3
    xdg.configFile."systemd/user/niri.service".target =
      "systemd/user/niri.d/00-session-target.conf";

    home.packages = with pkgs; [
      # Pornelius Hubert
      nirius
    ];
  };
}
