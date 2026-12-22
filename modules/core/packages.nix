{ pkgs, ... }:
{
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search nixpkgs wget
  environment.systemPackages = with pkgs; [
    # Tools
    ripgrep
    file
    lsof
    bat
    eza
    fzf
    fd

    # Editors
    vim
    micro

    # System
    exfatprogs
    efibootmgr
    e2fsprogs
    dmidecode
    pciutils
    usbutils
    sbctl # Secure Boot
    btop

    # Networking
    nmap
    wget
    socat
    rsync
    rclone
    openssl
    arp-scan

    # Archivers
    p7zip
    lz4
    zip
    unzip
    unrar

    # Media
    ffmpeg-full
    yt-dlp

    # Development
    jq
    gcc
    clang
    python3
    gnumake
    lazygit
    man-pages
    clang-tools
    nodejs_latest
    pi-coding-agent

    # Golang
    go
    air
    gopls
    delve
    gofumpt

    # Nix
    nixd
    nix-tree
    nix-update
    nixpkgs-fmt
    hydra-check
  ];

  programs = {
    git.enable = true;
    zsh.enable = true;
    nix-ld.enable = true;
    appimage.enable = true;
  };

  virtualisation.docker.enable = true;
}
