# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT License.
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{ config, lib, ... }:

{
  imports = [
    ./docker.nix
    ./podman.nix
    ./services
  ];

  options = {
    tsrk.containers.enable = lib.options.mkEnableOption "containers";
  };

  config = lib.mkIf config.tsrk.containers.enable {
    virtualisation.containers.registries.settings = {
      unqualified-search-registries = [
        "docker.io"
        "quay.io"
      ];
    };
  };
}
