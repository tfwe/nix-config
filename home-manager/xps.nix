{pkgs, ...}: {
  imports = [
    ./plasma.nix
    ./nvim.nix
  ];

  home = {
    username = "carlo";
    homeDirectory = "/home/carlo";
    packages = with pkgs; [
      firefox
      vesktop
      keepassxc
      vlc
      libreoffice
      git
      ripgrep
      fd
      btop
      wl-clipboard
      kdePackages.krohnkite
      kdePackages.plasma-pa
      numix-icon-theme-circle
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

  systemd.user.startServices = "sd-switch";

  home.stateVersion = "26.11";
}
