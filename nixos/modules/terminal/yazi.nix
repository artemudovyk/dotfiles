{ ... }:

{
  home-manager.sharedModules = [
    ({ pkgs, ... }: {
      programs.yazi = {
        enable = true;
        enableFishIntegration = true; # Automatically changes shell CWD on exit (press 'q')

        settings = {
          mgr = {
            show_hidden = true;
            sort_by = "alphabetical";
          };
        };
      };

      xdg.desktopEntries.yazi-term = {
        name = "Yazi";
        comment = "Terminal file manager";
        exec = "kitty -e ${pkgs.yazi}/bin/yazi %u";
        terminal = false;
        type = "Application";
        mimeType = [ "inode/directory" ];
        categories = [
          "System"
          "FileTools"
          "FileManager"
        ];
      };

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = [ "yazi-term.desktop" ];
        };
      };

      home.packages = with pkgs; [
        ffmpegthumbnailer # Video previews
        p7zip # Archive previews (.zip, .7z, .tar)
        jq # JSON formatting in previews
        poppler # PDF previews
        mediainfo
        exiftool
      ];
      # -- HM
    })
  ];
}
