# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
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
  cfg = config.tsrk.packages.music-production;
  arch = pkgs.stdenv.hostPlatform.qemuArch;
in
{
  imports = with self.homeManagerModules; [
    overlay-apricot
    overlay-reaper
    overlay-regency
    overlay-extrabold
    overlay-fluctus
    overlay-splicedd
  ];
  options = {
    tsrk.packages = {
      music-production = {
        enable = lib.options.mkEnableOption "the music production package bundle";
        plugins.enable = lib.options.mkEnableOption "additionnal plugins";
      };
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        home.packages = with pkgs; [
          furnace
          zenity # Needed for furnace apparently
          yabridge
          yabridgectl
          (lib.hiPrio wineWow64Packages.yabridge)
        ];
        xdg.configFile."REAPER/UserPlugins/reaper_reapack-${arch}.so" = {
          source = "${pkgs.reaper-reapack-extension}/UserPlugins/reaper_reapack-${arch}.so";
          force = true;
        };
        xdg.configFile."REAPER/UserPlugins/reaper_sws-${arch}.so" = {
          source = "${pkgs.reaper-sws-extension}/UserPlugins/reaper_sws-${arch}.so";
          force = true;
        };
      }
      (lib.mkIf cfg.plugins.enable {
        home.packages = with pkgs; [
          vital
          lsp-plugins
        ];
        tsrk.extPkgs = {
          apricot.install = true;
          reaper.install = true;
          regency.install = true;
          extrabold.install = true;
          fluctus.install = true;
          splicedd.install = true;
        };
      })
    ]
  );
}
