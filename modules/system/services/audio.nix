# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{ inputs, ... }:

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.tsrk.sound;
  kernelVersion = config.boot.kernelPackages.kernel.version;
in
{
  imports = [ inputs.nix-gaming.nixosModules.pipewireLowLatency ];
  options = {
    tsrk.sound = {
      enable = lib.options.mkEnableOption "hearing things (yes it's a feature you have the choice to not enable)";
      bufferSize = lib.options.mkOption {
        type = lib.types.int;
        description = "The buffer size for Pipewire to use (in samples). This will determinate the latency";
        default = 128; # This is a pretty sane default imo. Can be lower for higher-end hardware.
        example = 64;
      };

      sampleRate = lib.options.mkOption {
        type = lib.types.int;
        description = "The sample rate of Pipewire.";
        default = 48000;
        example = 44100; # Can be used when performing live.
      };

      focusriteSupport = lib.options.mkEnableOption "Focusrite audio interfaces support";
      useRTScheduling = lib.options.mkEnableOption "Realtime Scheduling for the 'audio' group";
      enableFFADO = lib.options.mkEnableOption "Free Firewire Audio Drivers";
    };
  };

  config = lib.mkIf config.tsrk.sound.enable (
    lib.mkMerge [
      {
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;

          extraConfig = {
            pipewire."10-clock-rate" = {
              "context.properties" = {
                "default.clock.rate" = config.tsrk.sound.sampleRate;
              };
            };

            client."11-alsa-rate" = {
              "alsa.properties"."alsa.rate" = cfg.sampleRate;
            };
          };

          lowLatency = {
            enable = true;
            quantum = config.tsrk.sound.bufferSize;
            rate = config.tsrk.sound.sampleRate;
          };
        };

        security.rtkit.enable = true;

        environment.systemPackages = with pkgs; [
          paprefs
          easyeffects
          qpwgraph
          pwvucontrol
          pulsemeeter
          pipewire.jack
        ];
      }
      (lib.mkIf cfg.useRTScheduling {
        security.pam.loginLimits = [
          {
            domain = "@audio";
            item = "memlock";
            type = "-";
            value = "unlimited";
          }
          {
            domain = "@audio";
            item = "rtprio";
            type = "-";
            value = "99";
          }
          {
            domain = "@audio";
            item = "nofile";
            type = "soft";
            value = "99999";
          }
          {
            domain = "@audio";
            item = "nofile";
            type = "hard";
            value = "99999";
          }
        ];

        services.udev.packages = [
          (pkgs.writeTextDir "etc/udev/rules.d/50-rt-audio.rules" ''
            KERNEL=="rtc0", GROUP="audio"
            KERNEL=="hpet", GROUP="audio"
            DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
          '')
        ];

        services.das_watchdog.enable = lib.mkDefault true;
      })
      (lib.mkIf cfg.enableFFADO {
        environment.systemPackages = [
          pkgs.ffado
        ];

        services.udev.packages = [ pkgs.ffado ];
      })
      (lib.mkIf config.tsrk.sound.focusriteSupport (
        lib.mkMerge [
          { environment.systemPackages = with pkgs; [ alsa-scarlett-gui ]; }
          (lib.mkIf (lib.versionOlder kernelVersion "6.7") {
            boot.extraModprobeConfig = ''
              ### FOCUSRITE SUPPORT

              ## Scarlett Gen 2
              # 6i6
              options snd_usb_audio vid=0x1235 pid=0x8203 device_setup=1
              # 18i8
              options snd_usb_audio vid=0x1235 pid=0x8204 device_setup=1
              # 18i20
              options snd_usb_audio vid=0x1235 pid=0x8201 device_setup=1

              ## Scarlett Gen 3
              # Solo
              options snd_usb_audio vid=0x1235 pid=0x8211 device_setup=1
              # 2i2
              options snd_usb_audio vid=0x1235 pid=0x8210 device_setup=1
              # 4i4
              options snd_usb_audio vid=0x1235 pid=0x8212 device_setup=1
              # 8i6
              options snd_usb_audio vid=0x1235 pid=0x8213 device_setup=1
              # 18i8
              options snd_usb_audio vid=0x1235 pid=0x8214 device_setup=1
              # 18i20
              options snd_usb_audio vid=0x1235 pid=0x8215 device_setup=1

              ## Clarett+ 8 Pre
              options snd_usb_audio vid=0x1235 pid=0x820c device_setup=1
            '';
          })
        ]
      ))
    ]
  );
}
