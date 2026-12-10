# Copyright (c) 2026 tsrk. <tsrk@tsrk.me>
# This file is licensed under the MIT license
# See the LICENSE file in the repository root for more info.

# SPDX-License-Identifier: MIT

{
  xkeyboard-config,
  qwerty-fr,
  writers,
}:

let
  symbolsPatcher =
    writers.writePython3Bin "patch-evdev" { flakeIgnore = [ "E501" ]; }
      ''
        from copy import copy
        import sys
        import xml.etree.ElementTree as ET

        CUSTOM_VARIANT_PATH = "./layoutList/layout/variantList/variant"
        XKB_VARIANT_LIST_PATH = "./layoutList/layout/configItem/name[.='us']/../../variantList"

        if __name__ == "__main__":
            custom_evdev = sys.argv[1]
            xkb_evdev = sys.argv[2]

            print("QWERTY-FR evdev rules:", custom_evdev)
            print("XKB evdev rules:", xkb_evdev)

            custom_tree = ET.parse(custom_evdev)
            xkb_tree = ET.parse(xkb_evdev)

            custom_root = custom_tree.getroot()
            xkb_root = xkb_tree.getroot()

            custom_variant = custom_root.find(CUSTOM_VARIANT_PATH)
            xkb_variant_list = xkb_root.find(XKB_VARIANT_LIST_PATH)
            xkb_variant_list.append(copy(custom_variant))

            print("Writing modified XKB evdev rules")
            xkb_tree.write(xkb_evdev)
      '';
in
xkeyboard-config.overrideAttrs (old: {
  nativeBuildInputs = old.nativeBuildInputs ++ [ symbolsPatcher ];

  postPatch =
    (old.postPatch or "")
    + "\n"
    + ''
      cat ${qwerty-fr}/etc/X11/xkb/symbols/us | tail -n +3 >> symbols/us
      patch-evdev ${qwerty-fr}/etc/X11/xkb/rules/evdev.xml rules/base.xml
    '';
})
