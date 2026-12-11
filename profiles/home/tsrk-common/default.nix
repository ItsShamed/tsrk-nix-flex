# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{ self, inputs, ... }:

{
  pkgs,
  lib,
  config,
  ...
}:

let
  pano-scrobbler =
    inputs.pano-scrobbler.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  key = ./.;

  imports = with self.homeManagerModules; [
    fcitx5
    mpd
    profile-x11
  ];

  tsrk = {
    mpd.enable = true;
    fcitx5 = {
      enable = true;
      groups = {
        "FR-dev/JP" = {
          defaultLayout = "us";
          defaultInputMethod = "mozc";
          items = {
            keyboard-us-qwerty-fr = "";
            mozc = "";
          };
        };
      };
    };
    packages.dev.enable = true;
    packages.compat.enable = true;
    packages.ops.enable = true;

    shell.kubeswitch.enable = true;
  };

  tsrk.shell.initExtra = lib.mkBefore ''
    asobu() {
      echo "Let's play!"
      export TSRK_PLAYGROUND_DIR="$(mktemp -dt playground.XXXXXX)"
      cd "$TSRK_PLAYGROUND_DIR"
      echo "Use 'modoru' to come back anytime"
    }

    modoru() {
      if [ -z "''${TSRK_PLAYGROUND_DIR+x}" ]; then
        echo "There is no playground to come back to…"
        return 1
      fi
      cd "$TSRK_PLAYGROUND_DIR"
      echo "You came back!"
    }
  '';

  # Fucking flatpak-managed-install that takes 1000000000000000000000 years to
  # install fucking flatpaks because fucking devs cannot package their fucking
  # software correctly
  # services.flatpak = {
  #   enable = true;
  #   packages = [ "com.fightcade.Fightcade" ];
  #   update = {
  #     onActivation = true;
  #     auto = {
  #       enable = true;
  #       onCalendar = "weekly";
  #     };
  #   };
  # };

  accounts.email.accounts = {
    tsrk = rec {
      address = "tsrk@tsrk.me";
      userName = address;
      realName = "tsrk.";
      imap = {
        host = "imap.mail.ovh.net";
        port = 993;
      };
      smtp = {
        host = "smtp.mail.ovh.net";
        port = 465;
        tls.enable = true;
      };
      signature = {
        showSignature = "append";
        text = ''
          tsrk.
          https://tsrk.me
        '';
      };
      primary = true;
      thunderbird.enable = true;
    };
  };

  programs.git = {
    signing = {
      signByDefault = true;
      key = "72F6EF68BE1CF6A6";
    };
    settings.user = {
      email = "tsrk@tsrk.me";
      name = "tsrk.";
    };
  };

  programs.ssh.settings =
    let
      forgeHost =
        extraConfig:
        {
          User = "root";
          IdentityFile = "~/.ssh/id_ed25519_forge";
        }
        // extraConfig;
      forgeBastion =
        hostname: extraConfig: forgeHost ({ HostName = hostname; } // extraConfig);
      proxiedForgeHost =
        proxyJump: extraConfig:
        lib.hm.dag.entryAfter [ proxyJump ] (
          forgeHost ({ ProxyJump = proxyJump; } // extraConfig)
        );
    in
    {
      # Forge Config
      ## Bastions and firewalls
      "3ie-bastion" = forgeBastion "bastion.iaas.3ie.epita.fr" { };
      "fw-cri" = forgeBastion "91.243.117.1" { };
      "lre-bastion" = forgeBastion "admin-svc.lre.iaas.epita.fr" { };
      "os-bastion" = forgeBastion "bastion.iaas.cri.epita.fr" { port = 2222; };
      "play-bastion" = forgeBastion "bastion.cri-playground.iaas.epita.fr" { };

      ## Specifc host configuration
      "gitlab.cri.epita.fr" = lib.hm.dag.entryBefore [ "*.cri.epita.fr" ] {
        ProxyJump = "none";
        GSSAPIAuthentication = "yes";
      };
      "ssh.cri.epita.fr" = lib.hm.dag.entryBefore [ "*.cri.epita.fr" ] {
        ProxyJump = "none";
        GSSAPIAuthentication = "yes";
        GSSAPIDelegateCredentials = "yes";
      };
      "git.forge.epita.fr" = lib.hm.dag.entryBefore [ "*.forge.epita.fr" ] {
        ProxyJump = "none";
        GSSAPIAuthentication = "yes";
      };

      ## Proxied hosts
      "*.3ie.fr" = proxiedForgeHost "fw-cri" { };
      "*.3ie.openstack.epita.fr" = proxiedForgeHost "3ie-bastion" { };
      "*.cri.epita.fr" = proxiedForgeHost "fw-cri" { };
      "*.forge.epita.fr" = proxiedForgeHost "fw-cri" { };
      "*.cri.openstack.epita.fr" = proxiedForgeHost "os-bastion" { };
      "*.cri_playground.openstack.epita.fr" = proxiedForgeHost "play-bastion" { };
      "*.lre.openstack.epita.fr" = proxiedForgeHost "lre-bastion" { };
    };

  home.packages = with pkgs; [
    deadnix
    teams-for-linux
    magic-wormhole
    protonplus
    anki

    # TODO: Bring back when they finish being silly
    # https://github.com/ventoy/Ventoy/issues/3224
    # https://github.com/NixOS/nixpkgs/issues/404663
    # ventoy-full
    tor
    tor-browser
    godotPackages_4_7.godot-mono
    pano-scrobbler
  ];

  programs.cava = {
    enable = lib.mkDefault true;
    settings = {
      general = {
        framerate = 60;
        autosens = 1;
        sensitivity = 11;
        bars = 18;
      };
      input.method = "pipewire";
      output = {
        channels = "mono";
        mono_option = "average";
      };
      smoothing.noise_reduction = 65;
    };
  };
  programs.rbw = {
    enable = lib.mkDefault true;
    settings.pinentry = lib.mkDefault pkgs.pinentry-gnome3;
  };

  programs.thunderbird.profiles."${config.home.username}".feedAccounts = {
    news = { };
    blogs = { };
    tech = { };
  };

  home.sessionPath = [
    "$HOME/.cargo/bin"
    "$GOPATH/bin"
    "$HOME/go/bin"
  ];

}
