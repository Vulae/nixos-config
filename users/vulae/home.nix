{
  inputs,
  lib,
  config,
  pkgs,
  nix-missing,
  my-keyboard,
  ...
}:
let
  blender-pkg = nix-missing.packages.${pkgs.stdenv.hostPlatform.system}.blender-cuda;
  my-keyboard-pkg = my-keyboard.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./nvim/nixvim.nix
  ];

  home = {
    username = "vulae";
    homeDirectory = "/home/vulae";

    sessionVariables = {
      MANPAGER = "nvim +Man!";
    };

    packages = with pkgs; [
      ffmpeg-full

      pciutils # Needed for neofetch to detect GPU
      wget
      bc # Command line calculator

      vesktop # Discord 

      # Epic games launcher
      (heroic.override {
        extraPkgs = pkgs': with pkgs'; [
          gamemode
        ];
      })

      # Minecraft
      (prismlauncher.override {
        jdks = [
          jdk17_headless
          jdk21_headless
          jdk25_headless
          zulu17
          zulu21
          zulu25
          graalvmPackages.graalvm-ce
          semeru-bin-17
          semeru-bin # 21
        ];
        additionalLibs = [
          # For c2me-gpu, Don't know what one I need.
          opencl-headers
          ocl-icd
          khronos-ocl-icd-loader
        ];
      })

      # Steam Proton
      protonup-qt
      protontricks

      bottles

      # Image editor / utilities
      gimp
      aseprite
      imagemagick

      vlc

      obs-studio

      # Gnome customization
      gnomeExtensions.hide-top-bar
      gnomeExtensions.blur-my-shell
      
      # Rust development tools
      cargo-info
      rusty-man
      cargo-show-asm
      cargo-flamegraph

      nix-init

      blender-pkg
    ];

    pointerCursor = {
      enable = true;
      gtk.enable = true;
      name = "Quintom_Ink";
      package = pkgs.quintom-cursor-theme;
      size = 24;
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface".color-scheme = "prefer-dark";
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = with pkgs.gnomeExtensions; [
          hide-top-bar.extensionUuid
          blur-my-shell.extensionUuid
        ];
      };
      "org/gnome/desktop/interface" = {
        clock-format = "12h";
      };
      "org/gnome/desktop/peripherals/mouse" = {
        accel-profile = "flat";
        speed = "0.4";
      };
      "org/gnome/desktop/input-sources" = {
        xkb-options = ["compose:ralt" "caps:backspace"];
      };
      # FIXME: When going into overview, fullscreen applications get resized with a 'fake' top bar, which is never visible.
      "org/gnome/shell/extensions/hidetopbar" = {
        mouse-sensitivity = false;
        animation-time-overview = 0;
        animation-time-autohide = 0;
        enable-intellihide = false;
      };
      "org/gnome/mutter" = {
        # FIXME: This doesn't seem to set correctly.
        check-alive-timeout = 60000;
      };
      "org/gnome/desktop/default-applications/terminal" = {
        exec = "kitty";
      };
      "org/gnome/desktop/privacy" = {
        remember-app-usage = false;
        remember-recent-files = false;
      };
    };
  };

  home.file.".XCompose".source = ./.XCompose;

  systemd.user.services.my-keyboard = {
    Unit = {
      Description = "Keyboard lighting effects";
      PartOf = ["graphical-session.target"];
      After = ["graphical-session.target"];
    };
    Service = {
      ExecStart = "${lib.getExe my-keyboard-pkg} --path ${config.home.homeDirectory}/.config/my-keyboard";
      Restart = "on-failure";
    };
    Install = {
      WantedBy = ["graphical-session.target"];
    };
  };
  home.file.".config/my-keyboard/".source = ./my-keyboard;

  # home.file.".config/autostart/wallpaper.sh".source = ./wallpaper.sh;

  gtk = {
    enable = true;
    iconTheme = {
      name = "candy-icons";
      package = pkgs.candy-icons;
    };
    theme = {
      name = "Sweet-Dark";
      package = pkgs.sweet;
    };
    cursorTheme = {
      name = "Quintom_Ink";
      package = pkgs.quintom-cursor-theme;
      size = 24;
    };
    gtk3.extraConfig = {
      Settings = ''
        gtk-application-prefer-dark-theme=1
      '';
    };
    gtk4.extraConfig = {
      Settings = ''
        gtk-application-prefer-dark-theme=1
      '';
    };
  };
  home.sessionVariables.GTK_THEME = "Sweet-Dark";

  programs.firefox = {
    enable = true;
    profiles.default = {
      settings = {
        "browser.compactmode.show" = true;
        "browser.uidensity" = 1;
        "browser.nova.enabled" = false; # Disable new firefox theme

        "general.autoScroll" = true;
        "clipboard.autocopy" = false;
        "middlemouse.paste" = false;
        "browser.tabs.searchclipboardfor.middleclick" = false;

        "browser.ml.enable" = false;
        "browser.ml.chat.enabled" = false;
        "browser.ml.chat.menu" = false;
        "browser.ml.linkPreview.enabled" = false;

        # Search with google lens button on images.
        "browser.search.visualSearch.featureGate" = false;

        "browser.tabs.groups.enabled" = false;

        "extensions.pocket.enabled" = false;

        # I have no clue but it makes font more readable.
        "gfx.font_rendering.cleartype_params.force_gdi_classic_for_families" = "";
        "gfx.font_rendering.cleartype_params.rendering_mode" = 1;
        "gfx.font_rendering.directwrite.use_gdi_table_loading" = false;
        "gfx.webrender.all" = true;

        "browser.newtabpage.activity-stream.showWeather" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.section.highlights.includeBookmarks" = false;
        "browser.newtabpage.pinned" = [
          {
            url = "https://youtube.com";
            label = "YouTube";
          }
          {
            url = "https://twitch.tv";
            label = "Twitch";
          }
          {
            url = "https://github.com";
            label = "GitHub";
          }
          {
            url = "https://reddit.com";
            label = "Reddit";
          }
          {
            url = "https://mail.google.com";
            label = "Gmail";
          }
          # {
          #   url = "https://google.com";
          #   label = "Google";
          # }
          {
            url = "https://wikipedia.org";
            label = "Wikipedia";
          }
          {
            url = "https://gchq.github.io/CyberChef/";
            label = "CyberChef";
          }
          {
            url = "https://hexed.it/";
            label = "HexEd.it";
          }
        ];

        "browser.search.suggest.enabled" = false;
        "browser.urlbar.showSearchSuggestionsFirst" = false;
        "browser.urlbar.suggest.bookmark" = false;
        "browser.urlbar.suggest.engines" = false;
        "browser.urlbar.suggest.history" = false;
        "browser.urlbar.suggest.openpage" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.recentsearches" = false;
        "browser.urlbar.suggest.searches" = false;
        "browser.urlbar.suggest.topsites" = false;
        "browser.urlbar.suggest.trending" = false;

        # I think firefox already uses cloudflare dns, but just incase so I don't use my ISPs shit dns.
        "network.connectivity-service.DNS_HTTPS.domain" = "cloudflare-dns.com";
        "network.connectivity-service.DNSv4.domain" = "cloudflare-dns.com";
        "network.connectivity-service.DNSv6.domain" = "cloudflare-dns.com";
        "network.dns.preferIPv6" = true;
        "dom.security.https_only_mode" = true;
        "network.dns.disablePrefetch" = true;
        

        "media.ffmpeg.enabled" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "media.hardware-video-decoding.enabled" = true;
        "media.hardware-video-encoding.enabled" = true;
        # For some reason needed to get more ffmpeg hardware supported formats?
        # But still not hardware decoders/encoders listed from ffmpeg
        "media.hardware-video-decoding.force-enabled" = true;
        "media.hardware-video-encoding.force-enabled" = true;

        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
      };
      userChrome = ''
        @namespace url("http://www.mozilla.org/keymaster/gatekeeper/there.is.only.xul"); /* only needed once */

        /* "Email image" button */
        #context-sendimage {
          display: none !important;
        }

        /* "Set as desktop background" button */
        #context-setDesktopBackground, #context-sep-sharing {
          display: none !important;
        }

        /* Send to device buttons */
        #context_sendTabToDevice, #context_sendTabToDeviceSeparator {display: none !important;}
        #context-sendpagetodevice, #context-sep-sendpagetodevice {display: none !important;}
        #contentAreaContextMenu #context-sendlinktodevice,
        #contentAreaContextMenu #context-sep-sendlinktodevice {display: none !important;}
      '';
      # TODO: Search engine icons
      search.engines = {
        bookmarks.metaData.hidden = true;
        tabs.metaData.hidden = true;
        history.metaData.hidden = true;
        actions.metaData.hidden = true;
        google.metaData.alias = "!g";
        ddg.metaData.hidden = true;
        bing.metaData.hidden = true;
        ebay.metaData.hidden = true;
        amazondotcom-us.metaData.hidden = true;
        perplexity.metaData.hidden = true;
        wikipedia.metaData.alias = "!w";
        github = {
          definedAliases = [ "!gh" ];
          urls = [{
            template = "https://github.com/search?q={searchTerms}&ref=opensearch";
          }];
          iconMapObj."32" = "https://github.com/favicon.ico";
        };
        youtube = {
          definedAliases = [ "!yt" ];
          urls = [{
            template = "https://www.youtube.com/results?search_query={searchTerms}&page={startPage}&utm_source=opensearch";
          }];
          iconMapObj."16" = "https://www.youtube.com/favicon.ico";
        };
        twitch = {
          definedAliases = [ "!tw" ];
          urls = [{
            template = "https://www.twitch.tv/search?term={searchTerms}";
          }];
          iconMapObj."32" = "https://www.twitch.tv/favicon.ico";
        };
        reddit = {
          definedAliases = [ "!r" ];
          urls = [{
            template = "https://www.reddit.com/search/?q={searchTerms}";
          }];
          iconMapObj."32" = "https://reddit.com/favicon.ico";
        };
        npm = {
          definedAliases = [ "!npm" ];
          urls = [{
            template = "https://www.npmjs.com/search?q={searchTerms}";
          }];
          # npmjs.com doesn't have its logo in an actual way we can use it cleanly.
          # so instead we just use it from this repo which is archived (but still seems to be the same logo)
          iconMapObj."64" = "https://raw.githubusercontent.com/npm/logos/refs/heads/master/npm%20square/n-64.png";
        };
        rust-docs = {
          definedAliases = [ "!rd" ];
          urls = [{
            template = "https://doc.rust-lang.org/std/index.html?search={searchTerms}";
          }];
          iconMapObj."196" = "https://doc.rust-lang.org/favicon.ico";
        };
        rust-crates-docs = {
          definedAliases = [ "!rc" ];
          urls = [{
            template = "https://docs.rs/releases/search?query={searchTerms}";
          }];
          iconMapObj."32" = "https://docs.rs/-/static/favicon.ico";
        };
        mdn = {
          definedAliases = [ "!mdn" ];
          urls = [{
            template = "https://developer.mozilla.org/search?q={searchTerms}";
          }];
          iconMapObj."16" = "https://developer.mozilla.org/favicon.ico";
        };
        nix-packages = {
          definedAliases = [ "!n" ];
          urls = [{
            template = "https://search.nixos.org/packages?query={searchTerms}";
          }];
          iconMapObj."16" = "https://search.nixos.org/favicon.png";
        };
        nix-options = {
          definedAliases = [ "!no" ];
          urls = [{
            template = "https://search.nixos.org/options?query={searchTerms}";
          }];
          iconMapObj."16" = "https://search.nixos.org/favicon.png";
        };
        nix-home-manager = {
          definedAliases = [ "!nhm" ];
          urls = [{
            template = "https://search.nixos.org/options?source=home_manager&query={searchTerms}";
          }];
          iconMapObj."180" = "https://home-manager-options.extranix.com/images/favicon.png";
        };
        my-anime-list = {
          definedAliases = [ "!mal" ];
          urls = [{
            template = "https://myanimelist.net/anime.php?q={searchTerms}";
          }];
          iconMapObj."48" = "https://myanimelist.net/favicon.ico";
        };
        minecraft-wiki = {
          definedAliases = [ "!mw" ];
          urls = [{
            template = "https://minecraft.wiki/w/Special:Search?search={searchTerms}";
          }];
          iconMapObj."32" = "https://minecraft.wiki/favicon.ico";
        };
        modrinth = {
          definedAliases = [ "!mm" ];
          urls = [{
            template = "https://modrinth.com/mods?q={searchTerms}";
          }];
          iconMapObj."64" = "https://modrinth.com/favicon.ico";
        };
      };
    };
  };
  # Firefox automatically overrides this file, so we have to just ignore the collision.
  home.file.".config/mozilla/firefox/default/search.json.mozlz4".force = lib.mkForce true;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Vulae";
        email = "vulae.f@gmail.com";
      };
      core = {
        editor = "nvim";
        pager = "nvim +Man!";
      };
    };
  };

  programs.gh.enable = true;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    initContent = ''
      setopt globdots
    '';
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "man" "rust" "gh" ];
    };
    shellAliases = {
      neofetch = "hyfetch";
    };
  };

  programs.kitty = {
    enable = true;
    shellIntegration.enableZshIntegration = true;
    themeFile = "Catppuccin-Mocha";
    font = {
      package = pkgs.cascadia-code;
      name = "CaskaydiaCoveNF-Regular";
    };
    settings = {
      confirm_os_window_close = 0;

      font_features = "CaskaydiaCoveNF-Regular -liga";

      notify_on_cmd_finish = "never";
      focus_follows_mouse = true;
      hide_window_decorations = true;

      background_opacity = "0.85";
      background_blur = 8;

      tab_bar_min_tabs = 2;
      tab_bar_background = "#1e1e2e";
      tab_bar_edge = "bottom";
      tab_bar_align = "left";
      tab_bar_margin_width = 8;
      tab_bar_style = "powerline";
      tab_powerline_style = "round";
      tab_activity_symbol = "*";
      tab_title_template = "{index}{activity_symbol}: {title}";
      active_tab_foreground = "#11111b";
      active_tab_background = "#cba6f7";
      active_tab_font_style = "bold-italic";
      inactive_tab_foreground = "#74c7ec";
      inactive_tab_background = "#11111b";
      inactive_tab_font_style = "normal";
    };
  };

  programs.btop = {
    enable = true;
    package = pkgs.btop-cuda;
    settings = {
      color_theme = "HotPurpleTrafficLight";
      theme_background = false;
      vim_keys = true;
      update_ms = 500;
      proc_per_core = true;
      proc_sorting = "memory";
      shown_boxes = "cpu gpu0 mem net proc";
      cpu_single_graph = true;
      gpu_mirror_graph = false;
    };
  };

  home.file.".config/neofetch/config.conf".source = ./neofetch.conf;
  programs.hyfetch = {
    enable = true;
    settings = {
      preset = "transgender";
      mode = "rgb";
      lightness = 0.65;
      color_align = {
          mode = "horizontal";
      };
      backend = "neofetch";
      pride_month_disable = false;
    };
  };

  # https://github.com/CapnKitten/BetterDiscord/tree/master/Themes/Material-Discord
  home.file.".config/vesktop/themes/CapnKitten.BetterDiscord.Material-Discord.css".text = ''
    @import url("https://capnkitten.github.io/BetterDiscord/Themes/Material-Discord/css/source.css");
  '';

  programs.fuzzel.enable = true;

  home.file.".config/niri/config.kdl".source = ./niri.kdl;

  programs.vscode = {
    enable = true;
    profiles.default = {
      enableExtensionUpdateCheck = false;
      enableUpdateCheck = false;
      userSettings = {
        "workbench.colorTheme" = "Dark Modern";
        "window.titleBarStyle" = "custom";
        "terminal.integrated.defaultProfile.linux" = "zsh";
        "security.workspace.trust.enabled" = false;
        "explorer.confirmDragAndDrop" = false;
        "explorer.confirmDelete" = false;
        "editor.stickyScroll.enabled" = false;
        "editor.autoClosingBrackets" = "always";
        "editor.inlayHints.enabled" = "offUnlessPressed";
        "editor.formatOnSave" = true;
        "editor.useTabStops" = false;
        "editor.quickSuggestions" = {
            "other" = "on";
            "comments" = "off";
            "strings" = "on";
        };
        "chat.disableAIFeatures" = true;
        "rust-analyzer.cargo.sysroot" = "discover";
        "rust-analyzer.check.command" = "clippy";
        "rust-analyzer.checkOnSave" = true;
        "svelte.enable-ts-plugin" = true;
        "svelte.plugin.svelte.runesLegacyModeCodeLens.enable" = false;
        "editor.defaultFormatter" = "esbenp.prettier-vscode";
        "tailwindCSS.includeLanguages" = {
          "sass" = "css";
        };
        "ostw.deltintegerPath" = "/home/vulae/.config/Code/User/globalStorage/deltin.overwatch-script-to-workshop/Server/bin/linux-x64/Deltinteger";
      };
      extensions = with pkgs.vscode-extensions; [
        rust-lang.rust-analyzer
        svelte.svelte-vscode
        bradlc.vscode-tailwindcss
        esbenp.prettier-vscode
        dbaeumer.vscode-eslint
        ecmel.vscode-html-css
        ms-dotnettools.csharp
        ms-dotnettools.csdevkit
        jnoortheen.nix-ide
        github.vscode-pull-request-github
        github.vscode-github-actions
      ] ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
        {
          name = "overwatch-script-to-workshop";
          publisher = "deltin";
          version = "3.12.2";
          hash = "sha256-Ogkp9mlSLf5sFD2Lo4xDeRDja2Jp+sFnt0v98N62vR4=";
        }
      ];
    };
  };

  programs.zed-editor = {
    enable = true;
    extensions = [
      "nix"
      "catppuccin"
      "catppuccin-icons"
      # "snippets"
      "codebook" # Spellchecker
      "toml"
      "basher" # Bash language server
      "assembly"
      "html"
      "html-snippets"
      "svelte"
      "svelte-snippets"
      "css-modules-kit"
      "scss"
      "typescript-snippets"
    ];
    extraPackages = (with pkgs; [
      nixd
      nil
    ]);
    userSettings = {
      agent.enabled = false;
      theme = "Catppuccin Mocha";
      vim_mode = true;
      relative_line_numbers = true;
      git.inline_blame.enabled = false;
      format_on_save = "on";
    };
  };

  programs.mangohud = {
    enable = true;
    settings = {
      wine = true;
      winesync = true;

      gamemode = true;

      core_load = true;
      cpu_mhz = true;
      cpu_power = true;
      cpu_temp = true;

      gpu_power = true;
      gpu_temp = true;
      gpu_core_clock = true;
      vram = true;

      resolution = true;
      frametime = true;

      procmem = true;
      ram = true;

      io_read = true;
      io_write = true;

      # Hide by default, enable again by Shift_R+F12
      no_display = true;
    };
  };

  services.easyeffects.enable = true;

  home.file.".local/state/steam-presence/TEMP_FIX".text = ''
    steam-presence automatically CHDIR to here, which isn't automatically created.
    This file is here so that it always exists.
  '';

  systemd.user.startServices = "sd-switch";

  home.stateVersion = "26.11";
}
