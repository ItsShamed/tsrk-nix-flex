# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  self,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    self.nixosModules.profile-tsrk-common
    self.nixosModules.gamescope
    self.nixosModules.hyprland
    self.nixosModules.gns3
    self.nixosModules.amdgpu
    (self.lib.generateFullUser "tsrk" {
      canSudo = true;
      initialPassword = "changeme";
      moreGroups = [
        "adbusers"
        "libvirtd"
        "libvirt"
        "kvm"
        "scanner"
        "lp"
        "wireshark"
      ];
      modules = [ ./user.nix ];
    })
    ./disk.nix
    ./hardware-config.nix
  ];

  environment.systemPackages = with pkgs; [
    mouse_m908
    wireshark
  ];

  tsrk.programs.gamescope.enable = true;
  tsrk.packages.pkgs = {
    gaming.enable = true;
    android.enable = true;
  };

  tsrk.hyprland.enable = true;

  tsrk.sound = {
    focusriteSupport = true;
    useRTScheduling = true;
    bufferSize = 64;
  };

  services.pipewire.extraConfig.pipewire."10-tsrk-issues" = {
    "context.properties"."default.clock.max-quantum" = 128;
  };

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      hplipWithPlugin
      cups-filters
      cups-browsed
    ];
  };

  hardware.sane = {
    enable = true;
    extraBackends = with pkgs; [
      hplipWithPlugin
      sane-airscan
    ];
  };

  hardware.logitech.wireless = {
    enable = true;
    enableGraphical = true;
  };

  tsrk.gns3.enable = true;

  tsrk.packages.pkgs.java.jdk.extraPackages = with pkgs; [
    temurin-jre-bin-17
    jdk25
  ];

  tsrk.packages.pkgs.csharp = {
    enable = true;
    ide.enable = true;
  };

  time.hardwareClockInLocalTime = true;
  services.automatic-timezoned.enable = lib.mkDefault true;

  programs.wireshark.enable = true;

  services.xserver.displayManager.setupCommands = ''
    ${pkgs.xrandr}/bin/xrandr --rate 165
    ${pkgs.xset}/bin/xset r rate 230 40
  '';

  # This is horrible for Minecraft PvP lmao
  services.libinput.mouse.middleEmulation = false;

  services.openssh.settings.StreamLocalBindUnlink = true;

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
  };

  tsrk.x11.amdgpu = {
    enable = true;
    freeSync = true;
    # https://wiki.archlinux.org/title/AMDGPU#Reduce_output_latency
    pageFlip = false;
    tearFree = false;
  };

  services.pipewire.lowLatency.alsa = {
    enable = true;
    devicePattern = "~alsa_output.usb-Focusrite_Scarlett_18i8.*";
  };

  # TODO: Remove this when it will be wired (hopefully one day)
  services.udev.packages =
    let
      disableXHC0 = pkgs.writeShellScript "disable-xhc0" ''
        echo XHC0 > /proc/acpi/wakeup
      '';
    in
    with pkgs;
    [
      # (writeTextDir "etc/udev/rules.d/81-wowlan.rules" ''
      #   ACTION=="add", SUBSYSTEM=="net", KERNEL=="wl*", RUN+="${lib.getExe pkgs.iw} phy0 wowlan enable magic-packet"
      # '')
      # This prevent locking up when suspending
      (writeTextDir "etc/udev/rules.d/14-fix-broken-xhci" ''
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x1022", ATTR{device}=="0x14e3", RUN+="${disableXHC0}"
      '')
      (writeTextDir "etc/udev/rules.d/70-lc87.rules" ''
        KERNEL=="hidraw*", ATTRS{idVendor}=="056a", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0ac3", TAG+="uaccess"
      '')
      sane-airscan
    ];

  services.displayManager.sddm.wayland.enable = true;

  boot.initrd.network = {
    enable = true;
    ssh = {
      enable = true;
      authorizedKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPL8iPsWQkF5FLBzr6q5MlLWkUCTskIhelkSkKeTJC16 cardno:33_753_805"
      ];
      hostKeys = [
        "/etc/secrets/initrd/ssh_host_rsa_key"
        "/etc/secrets/initrd/ssh_host_ed25519_key"
      ];
    };
  };

  hardware.amdgpu.zluda.enable = true;

  power.ups = {
    enable = true;
    ups.eaton-pro-1200 = {
      driver = "usbhid-ups";
      port = "auto";
      directives = [
        ''vendorId = "0463"''
        ''productId = "ffff"''
      ];
      description = "Eaton Ellipse PRO 1200";
    };
    upsmon.monitor.eaton-pro-1200.user = "tsrk";
    users.tsrk = {
      actions = [ "SET" ];
      instcmds = [ "ALL" ];
      upsmon = "primary";
    };
  };
}
