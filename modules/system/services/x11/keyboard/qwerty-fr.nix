# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{ self, ... }:

{
  config,
  lib,
  pkgs,
  ...
}:

let
  xkb_patched = pkgs.qwerty-fr.xkeyboard-config.override {
    xkeyboard-config = pkgs.xkeyboard-config_custom {
      layouts = config.services.xserver.xkb.extraLayouts;
    };
  };
in
{
  imports = [ self.nixosModules.overlay-qwerty-fr ];

  options = {
    tsrk.qwerty-fr = {
      enable = lib.options.mkEnableOption "the French QWERTY keyboard layout";
    };
  };

  config = lib.mkIf config.tsrk.qwerty-fr.enable {
    services.xserver.xkb.dir = lib.mkOverride 999 "${xkb_patched}/etc/X11/xkb";
    environment.sessionVariables.XKB_CONFIG_ROOT = lib.mkOverride 999 config.services.xserver.xkb.dir;

    services.xserver.xkb = {
      layout = "us";
      variant = lib.mkDefault "qwerty-fr";
    };
  };
}
