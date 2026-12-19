{
  config,
  pkgs,
  ...
}:
let
  scripts = import ../../pkgs/scripts.nix { inherit pkgs; };

  # Declarative Android SDK for Android/KMP development (read-only, in the Nix store).
  # Add versions here if a project needs a different compileSdk / build-tools.
  androidSdk =
    (pkgs.androidenv.composeAndroidPackages {
      platformVersions = [
        "36"
        "37"
      ];
      buildToolsVersions = [
        "35.0.0"
        "36.0.0"
      ];
      includeEmulator = true;
      includeSystemImages = true;
      systemImageTypes = [ "google_apis" ];
      abiVersions = [ "x86_64" ];
      includeNDK = false;
    }).androidsdk;
  androidSdkRoot = "${androidSdk}/libexec/android-sdk";
in
{
  imports = [ ../../modules/home ];

  # Stable SDK path for Android Studio (its settings expect ~/Android/Sdk); points at the read-only nix SDK.
  home.file."Android/Sdk".source = androidSdkRoot;

  home.packages = with pkgs; [
    jetbrains.idea
    (haskellPackages.ghcWithPackages (pkgs: with pkgs; [ stack ]))
    # (python312.withPackages (
    #   p: with p; [
    #     numpy
    #     pandas
    #     scipy
    #     matplotlib
    #     requests
    #     seaborn
    #     beautifulsoup4
    #   ]
    # ))
    cifs-utils # Used for mounting smb shares
    sqlite
    alacritty
    kitty
    hyprlock
    hypridle
    nwg-look
    go
    cemu # Wii U Emulation
    ryubing # Switch Emulation
    scripts.gamemode
    scripts.takeScreenshot
    scripts.nixSearch
    scripts.nixClean
    scripts.fzfMove
    # handbrake
    vlc
    makemkv
    mkvtoolnix # Matroska tools for Linux/Unix
    feishin # Client for self hosted music streaming
    odin
    ols
    tree-sitter
    gcc
    reaper
    alsa-lib
    jack2
    vscodium
    jetbrains-toolbox
    pv # Tool for monitoring the progress of data through a pipeline
    opencode
    clojure
    clojure-lsp
    clj-kondo
    cljfmt
    jdk25 # Full JDK (Android Gradle Plugin needs javac/jlink)
    androidSdk # sdkmanager, adb, emulator, avdmanager
    android-studio # uses ~/Android/Sdk (symlink to the nix SDK, see home.file above)
    gdu
    _7zz
    unar
    proton-vpn

    # These might be useful for setting up oauth for mail
    # oama # OAuth credential manager
    # cyrus-sasl-xoauth2
    gamescope
    # Dolphin scaled up, since Qt 6 apps fall back to a small default font
    (pkgs.symlinkJoin {
      name = "dolphin-scaled";
      paths = [ pkgs.kdePackages.dolphin ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/dolphin --set QT_SCALE_FACTOR 1.25
      '';
    })
    kdePackages.ffmpegthumbs # Video thumbnails in Dolphin
    kdePackages.ark # Compress/extract menus in Dolphin
    p7zip # Provides the `7z` command Ark looks for
  ];

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };

  homeModules = {
    btop.enable = true;
    wlogout.enable = true;
    waybar.enable = true;
    git.enable = true;
    zsh = {
      enable = true;
      extraAliases = {
        bh = "home-manager switch --flake ~/nix-config/#desktop";
        bs = "sudo nixos-rebuild switch --flake ~/nix-config#desktop";
        cl = "claude";
      };
      initExtra = ''
        export PATH=$PATH:$(go env GOPATH)/bin
        export PATH="/home/andreas/.emacs.d/bin:$PATH"
        export ANDROID_HOME=${androidSdkRoot}
        export ANDROID_SDK_ROOT=${androidSdkRoot}
        # avdmanager saves AVDs under $XDG_CONFIG_HOME/.android/avd, but the emulator looks in ~/.android/avd
        export ANDROID_AVD_HOME=$HOME/.config/.android/avd
        export LADSPA_PATH=/usr/lib/ladspa:
        export PATH="$HOME/.local/bin:$PATH"
      '';
    };
    firefox.enable = true;
    tmux.enable = true;
    emacs.enable = true;
    kitty.enable = true;
    nvimConfig = {
      enable = true;
      setBuildEnv = true;
      withBuildTools = true;
    };
    applications = {
      basics.enable = true;
      cliTools.enable = true;
      cyberTools.enable = false;
      games.enable = true;
    };
    theme.enable = false;
  };

  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
    cursor = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };
    targets.waybar.enable = false;
    targets.firefox.profileNames = [ "andreas" ];
  };

  home.pointerCursor.enable = true;

  homeModules.hyprlandConfig = {
    enable = true;
    additionalConfig = ''
      hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@144", position = "2560x0", scale = 1 })
      hl.monitor({ output = "DP-3", mode = "2560x1440@60", position = "0x0", scale = 1 })

      hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1", default = true })
      hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1" })
      hl.workspace_rule({ workspace = "3", monitor = "DP-3" })
      hl.workspace_rule({ workspace = "4", monitor = "DP-3" })
      hl.workspace_rule({ workspace = "7", monitor = "HDMI-A-1" })
      hl.workspace_rule({ workspace = "8", monitor = "HDMI-A-1" })
      hl.workspace_rule({ workspace = "9", monitor = "HDMI-A-1" })
    '';
  };

  programs.home-manager.enable = true;
  programs.nushell = {
    enable = true;
    loadSessionVariables = true;
  };
  nixpkgs = {
    overlays = [ ];
    config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
      android_sdk.accept_license = true;
    };
  };

  home = {
    username = "andreas";
    homeDirectory = "/home/andreas";
    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  # Video thumbnails for Thunar without the film-strip overlay: the stock entry
  # minus -f, with a priority above Tumbler's built-in ffmpeg plugin (2).
  xdg.dataFile."thumbnailers/ffmpegthumbnailer.thumbnailer".source =
    pkgs.runCommand "ffmpegthumbnailer.thumbnailer" { } ''
      sed 's/ -f$//' ${pkgs.ffmpegthumbnailer}/share/thumbnailers/ffmpegthumbnailer.thumbnailer > $out
      printf '\n[X-Tumbler Settings]\nPriority=3\n' >> $out
    '';

  # Import dotfile configs
  xdg.configFile."dunst".source = ../../dotfiles/dunst;
  xdg.configFile."rofi".source = ../../dotfiles/rofi;

  services.syncthing.enable = true;
  services.hypridle = {
    settings = {
      general = {
        after_sleep_cmd = "hyprctl dispatch dpms on";
        ignore_dbus_inhibit = false;
        lock_cmd = "hyprlock";
      };
      listener = [
        {
          timeout = 900;
          on-timeout = "hyprlock";
        }
        {
          timeout = 1200;
          on-timeout = "hyprctl dispatch dpms off";
          on-resume = "hyprctl dispatch dpms on";
        }
      ];
    };
  };

  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      setSessionVariables = true;
      music = "${config.home.homeDirectory}/Media/Music";
      videos = "${config.home.homeDirectory}/Media/Videos";
      pictures = "${config.home.homeDirectory}/Media/Pictures";
      download = "${config.home.homeDirectory}/Downloads";
      documents = "${config.home.homeDirectory}/Documents";
      desktop = null;
    };
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "23.11";
}
