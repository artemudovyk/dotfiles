{ ... }:

{
  home-manager.sharedModules = [
    ({ pkgs, ... }: {
      home.packages = with pkgs; [
        (wl-kbptr.overrideAttrs (old: {
          mesonFlags = (old.mesonFlags or [ ]) ++ [ "-Dopencv=enabled" ];
          buildInputs = (old.buildInputs or [ ]) ++ [
            opencv
            pixman
          ];
        }))
        wlrctl
      ];

      # Configure wl-kbptr settings
      xdg.configFile."wl-kbptr/config".text = ''
        [general]
        modes=tile,bisect

        [mode_tile]
        label_color=#fffffffd
        label_select_color=#ffdd00fd
        unselectable_bg_color=#22222266
        selectable_bg_color=#22222244
        selectable_border_color=#ffffff88
        label_font_family=sans-serif
        label_font_size=8 50% 100
        label_symbols=abcdefghijklmnopqrstuvwxyz

        [mode_floating]
        source=detect
        label_color=#fffffffd
        label_select_color=#ffdd00fd
        unselectable_bg_color=#222222cc
        selectable_bg_color=#222222aa
        selectable_border_color=#ffffffaa
        label_font_family=sans-serif bold
        label_font_size=20 20% 20
        label_symbols=abcdefghijklmnopqrstuvwxyz
      '';
      # -- HM
    })
  ];
}
