{
  config,
  lib,
  pkgs,
  ...
}: {
  nixpkgs = {
    hostPlatform = lib.mkDefault "x86_64-linux";
    config = {
      allowUnfree = true;
      cudaSupport = false;
    };
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" "carlo" ];
  };
  nix.gc.automatic = true;

  # Boot & Hardware (Dell XPS 15 7590, 500 GB NVMe)
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usb_storage"
    "sd_mod"
    "rtsx_pci_sdmmc"
  ];
  boot.kernelModules = [ "kvm-intel" ];
  hardware.enableRedistributableFirmware = lib.mkDefault true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot";
  };

  # 8 GB RAM optimizations (keep /tmp on disk, zram + 8 GiB swapfile)
  boot.tmp.useTmpfs = false;
  boot.tmp.cleanOnBoot = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

  # NVIDIA GTX 1650 (Turing) Optimus PRIME offload
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    nvidiaSettings = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    prime.offload = {
      enable = true;
      enableOffloadCmd = true;
    };
  };

  # Desktop & Display (Plasma 6 + SDDM Wayland)
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  programs.xwayland.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Laptop UX, Networking & Audio
  networking.hostName = "xps";
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
    allowedTCPPorts = [ 22 ];
    allowedUDPPorts = [ config.services.tailscale.port ];
    checkReversePath = "loose";
  };
  hardware.bluetooth.enable = true;

  services.tailscale.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };
  programs.ssh.startAgent = true;

  programs.fuse.userAllowOther = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;

  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
  services.fstrim.enable = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Timezone & Locale
  time.timeZone = "America/Edmonton";
  i18n.defaultLocale = "en_CA.UTF-8";

  # Fonts
  fonts.packages = with pkgs; [
    nerd-fonts.agave
    roboto
  ];
  fonts.fontconfig.defaultFonts = {
    monospace = [ "Agave Nerd Font Mono" ];
    sansSerif = [ "Roboto" ];
    serif = [ "Roboto" ];
  };

  # Shell & User (set password interactively during install)
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      ${pkgs.any-nix-shell}/bin/any-nix-shell fish --info-right | source
    '';
  };

  users.users.carlo = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" "video" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHNx18NSj3eSyULkt6szSC8a7Binsdon+SbCf9rOZRc2 carlo@pc"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ4Ogz7/iVKUtkXBEdxzdBdz/hyHx2ERoVY8f2aTllf8 carlo@wsl"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGnCdtB7yCC9iY8ZdYG6O7AhBa7pxKQ3pRmxsdUfrUh5 carlo@raspberry-pi"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJM5Yvw+yuQjyZyyRmF/hHuTb40XiVoWXVhtup3h9KVV carlo@pi"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOl/pQlRGwrYDGFUZ4iNf5/o6aezLjrahdkG+jWtIdYp hermes-pi-to-wsl"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICcHM3MP5d+Exp4UkUFgb9GmS2SSjyoT/cudskDjkPUe nixpi"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINr5QrsZZfDFjJaqhpnRapaXp+2NYLiB9MEMp2d4W3QW pixel8"
    ];
  };

  environment.systemPackages = with pkgs; [
    curl
    pciutils
    vim
    wget
  ];

  system.stateVersion = "26.11";
}
