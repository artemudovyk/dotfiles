# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, lib, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Warsaw";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_DK.UTF-8";

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.displayManager.defaultSession = lib.mkForce "plasma";
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us,pl,ua";
    variant = "";
    # Switch layout with Alt+Shift (or choose "grp:win_space_toggle" for Super+Space)
    options = "grp:alt_shift_toggle";
  };

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      # Standard Brother driver collection (includes L-series PPDs)
      brlaser
      cups-brother-hll2350dw # Generic driver compatible with HL/DCP monobw laser series
    ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true; # Opens port 5353 for local network discovery
  };

  # Open standard CUPS / IPP ports on the local firewall
  networking.firewall.allowedUDPPorts = [
    631
    5353
  ];
  networking.firewall.allowedTCPPorts = [ 631 ];

  # Enable SANE for scanning over network if using the scanner functionality
  hardware.sane = {
    enable = true;
    extraBackends = with pkgs; [
      sane-airscan # Driverless scanning via eSCL / WSD
    ];
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."artud" = {
    isNormalUser = true;
    # TODO: add hashedPassword through sops
    # nix shell nixpkgs#mkpasswd
    # mkpasswd -m sha-512
    description = "Artem Udovyk";
    extraGroups = [
      "networkmanager"
      "wheel"
      "plex"
      "docker"
      "corectrl"
      "lpadmin" # Grants CUPS administration rights
      "scanner" # Required for document scanning
      "lp" # Required for printing access
      "i2c" # To communicate with external monitors and control brightness
    ];
    shell = pkgs.fish;
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enables Flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    git
    keyd
    ddcutil
  ];

  nix.settings = {
    cores = 10;
    max-jobs = 2;
  };

  boot.extraModprobeConfig = ''
    options btusb disable_autosuspend=Y
  '';

  # Plex
  services.plex = {
    enable = true;
    openFirewall = true;
  };

  virtualisation.docker = {
    enable = true;
    # Automatically clean up unused containers/images weekly
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # Enable fish on a system level to allow to use it as a default shell for my user
  programs.fish.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Disable basic time-only GC
  # nix.gc.automatic = false;
  #
  # # Custom GC service that keeps the last 10 generations AND deletes older than 14 days
  # systemd.services.nix-gc-smart = {
  #   description = "Smart Nix Garbage Collection";
  #   serviceConfig = {
  #     Type = "oneshot";
  #     ExecStart = pkgs.writeShellScript "nix-gc-smart" ''
  #       # 1. Delete generations older than 14d, BUT strictly keep at least the last 10
  #       ${pkgs.nix}/bin/nix-env --delete-generations +10 -p /nix/var/nix/profiles/system
  #
  #       # 2. Collect garbage unreachable by remaining generations/symlinks
  #       ${pkgs.nix}/bin/nix-collect-garbage
  #     '';
  #   };
  # };
  #
  # systemd.timers.nix-gc-smart = {
  #   wantedBy = [ "timers.target" ];
  #   timerConfig = {
  #     OnCalendar = "weekly";
  #     Persistent = true;
  #   };
  # };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  services.keyd = {
    enable = true;
    keyboards = {
      mm720 = {
        ids = [
          "2516:0141"
          "0406:2814"
        ];
        settings = {
          main = {
            homepage = "enter";
          };
        };
      };
    };
  };

  # Enable the xpadneo driver module for Xbox Bluetooth controllers
  # hardware.xpadneo.enable = true;

  # Ensure force-feedback support is enabled in kernel
  boot.kernelModules = [ "ff-memless" ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      glibc
      util-linux
    ];
  };

  boot.kernel.sysctl = {
    "fs.inotify.max_user_watches" = 524288;
    "fs.inotify.max_user_instances" = 1024;
    "fs.inotify.max_queued_events" = 32768;
  };

  hardware.keyboard.qmk = {
    enable = true;
    keychronSupport = true;
  };

  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
  };

  systemd.services.disable-acpi-wakeup = {
    description = "Disable ACPI wakeup for AMD PCIe/USB controllers";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/bash -c 'for dev in GPP0; do if grep -q \"$dev.*enabled\" /proc/acpi/wakeup; then echo $dev > /proc/acpi/wakeup; fi; done'";
    };
  };

  # Loads the i2c-dev kernel module and sets up /dev/i2c-* udev rules
  hardware.i2c.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
