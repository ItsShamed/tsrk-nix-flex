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

  terminate = pkgs.writeShellScript "terminate-wrapper" ''
    exec niri msg action quit
  '';
in
{
  imports = with self.homeManagerModules; [ session-targets ];

  options = {
    tsrk.niri = {
      enable = lib.mkEnableOption "tsrk's Niri configuration";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        tsrk.sessionTargets.enable = lib.mkDefault true;

        wayland.windowManager.niri = {
          enable = lib.mkDefault true;
          # Systemd package should be installed in system-wide configuration
          systemd.enable = !(nixosConfig.programs.niri.enable or false);
          extraConfig = lib.mkBefore ''include "${./static-config.kdl}"'';
          settings = {
            binds = {
              "Mod+Return" = {
                _props.hotkey-overlay-title = "Open Terminal: kitty";
                spawn = [
                  "${launch}"
                  "${lib.getExe config.programs.kitty.package}"
                ];
              };

              "Mod+D" = {
                _props.hotkey-overlay-title = "Launch a program";
                spawn = lib.flatten [
                  "${menu}"
                  (
                    if config.programs.rofi.enable then
                      [
                        "rofi"
                        "-show"
                        "drun"
                      ]
                    else
                      "${lib.getExe' pkgs.bemenu "bemenu-run"}"
                  )
                ];
              };

              "Mod+Shift+E" =
                if config.programs.rofi.enable then
                  {
                    _props.hotkey-overlay-title = "Power Menu";
                    spawn = [
                      "rofi"
                      "-show"
                      "p"
                      "-modi"
                      "p:rofi-power-menu --logout ${terminate}"
                    ];
                  }
                else
                  {
                    _props.hotkey-overlay-title = "Shut down";
                    quit = { };
                  };
            };
          };
        };

        specialisation = {
          light.configuration = {
            wayland.windowManager.niri.settings = {
              layout.border = {
                inactive-color = "#e1e2e7";
                active-color = "#3760bf";
                urgent-color = "#c64343";
              };
            };
          };
          dark.configuration = {
            wayland.windowManager.niri.settings = {
              layout.border = {
                inactive-color = "#24283b";
                active-color = "#c0caf5";
                urgent-color = "#db4b4b";
              };
            };
          };
        };

        home.packages = with pkgs; [
          # Pornelius Hubert
          nirius
        ];
      }
      (lib.mkIf
        (config.i18n.inputMethod.enable && config.i18n.inputMethod.type == "fcitx5")
        {
          wayland.windowManager.niri.settings = {
            environment = {
              GTK_IM_MODULE = null;
            };
          };
        }
      )
    ]
  );
}
