{outputs, pkgs, ...}: let
  system = pkgs.stdenv.hostPlatform.system;
in {
  imports = [
    ./plasma-xps.nix
    ./nvim.nix
  ];

  home = {
    username = "carlo";
    homeDirectory = "/home/carlo";
    packages = with pkgs; [
      antigravity-fhs
      firefox
      vesktop
      keepassxc
      vlc
      libreoffice
      git
      gh
      ripgrep
      fd
      btop
      tmux
      fzf
      jq
      wl-clipboard
      rclone
      tailscale-systray
      uv
      python3
      mangohud
      protonup-qt
      kdePackages.krohnkite
      kdePackages.plasma-pa
      kdePackages.qtstyleplugin-kvantum
      numix-icon-theme-circle
      outputs.packages.${system}.sweet-mars
      outputs.packages.${system}.QuarksSplashDarker
    ];
  };

  programs.home-manager.enable = true;
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Carlo";
        email = "carloflores953@gmail.com";
      };
      core = {
        editor = "nvim";
      };
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks = {
      "pc" = {
        hostname = "100.96.210.70";
        user = "carlo";
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
      };
      "pc-win" = {
        hostname = "100.68.237.105";
        user = "Carlo";
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
      };
      "pi" = {
        hostname = "100.106.27.40";
        user = "carlo";
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
      };
      "hermes" = {
        hostname = "100.88.215.63";
        user = "carlo";
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
      };
      "hermes-lan" = {
        hostname = "192.168.2.55";
        user = "carlo";
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
      };
      "*" = {
        serverAliveInterval = 30;
        serverAliveCountMax = 3;
        addKeysToAgent = "yes";
      };
    };
  };

  systemd.user.services.rclone-gdrive = {
    Unit = {
      Description = "Mount Google Drive (gdrive:) via rclone";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
      ConditionPathExists = "%h/.config/rclone/rclone.conf";
    };
    Service = {
      Type = "notify";
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/Drive";
      ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: %h/Drive --vfs-cache-mode writes --vfs-cache-max-age 1h --dir-cache-time 5m --poll-interval 30s";
      ExecStop = "/run/wrappers/bin/fusermount -u %h/Drive";
      Restart = "on-failure";
      RestartSec = "10s";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  systemd.user.startServices = "sd-switch";

  home.stateVersion = "26.11";
}
