{ pkgs, ... }:

{
  home-manager.sharedModules = [
    {
      home.packages = with pkgs; [
        warpd
      ];

      # 2. Configure warpd settings (Optional customization)
      xdg.configFile."warpd/config".text = ''
        # Adjust cursor movement parameters if needed
        speed: 100
        acceleration: 1000
        hint_bgcolor: #222222
        hint_fgcolor: #ffffff
      '';
      # -- HM
    }
  ];
}
