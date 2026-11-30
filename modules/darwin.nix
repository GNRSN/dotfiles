{
  apple-fonts,
  system,
  self,
}:
{ pkgs, config, ... }:
{
  system.primaryUser = "gnrsn";

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (pkgs.lib.getName pkg) [
      "graphite-cli"
      "graphite-cli-unwrapped"
      "mongodb-ce"
      "mongosh"
    ];

  environment.systemPackages = with pkgs; [
    # Better cat, colors etc
    bat
    # Resource monitor tui
    btop
    # Logs parser util, nixpkgs only had the rust port which is not feature complete but should suffice
    # NOTE: For work
    bunyan-rs
    # Shell completion generator
    carapace
    # GNU utils, MacOS only ships with a subset + keep versions fresh
    coreutils
    # Better git diff visualisation, usable by e.g. lazygit as well
    delta
    # Another, even smarter git diff visualisation tool, built on tree sitter
    difftastic
    # Better ls
    eza
    # Make json greppable (50x faster)
    fastgron
    # Better find
    fd
    # Audio/video converter and recorder
    ffmpeg
    # Fuzzy finder
    fzf
    # Keep version fresh, xcode updates slowly
    git
    # Scan for secrets in git commits/history
    gitleaks
    # Github cli
    gh
    # Github tui extension for gh cli
    gh-dash
    # Markdown renderer
    glow
    # GNU Privacy guard, "backend" for password-store
    gnupg
    # Graphite cli
    graphite-cli
    # Agent first multiplexer
    herdr
    # Cli benchmarking tool
    hyperfine
    # MacOS border for active window
    jankyborders
    # json processor/query tool
    jq
    # jq TUI playground
    jqp
    # Git compatible vcs
    jujutsu
    # jujutsu tui 1
    lazyjj
    # jujutsu tui 2
    jjui
    # Git TUI
    lazygit
    # Automatic merge tool
    mergiraf
    # Toolchain manager
    mise
    # Mongodb community edition (for local development)
    mongodb-ce
    # Mongodb cli interface
    mongosh
    # Roaming-friendly remote shell over UDP
    mosh
    # Better Vim
    neovim
    # Neovim gui
    neovide
    # Nix-dsl formatter, Mason.nvim doesn't provide arm/darwin version
    nixfmt
    # Cross platform prompt
    oh-my-posh
    # GNU password-store (key manager)
    pass
    # Automatic checks before committing
    pre-commit
    # Faster grep
    ripgrep
    # Rust toolchain
    rustup
    # Easy symlinks for dotfiles
    stow
    # Libsql, better sqlite
    # NOTE: sqld is libsql including some extras
    sqld
    # Gitea cli
    tea
    # Turso cli
    turso-cli
    # Cli file manager
    yazi
    # Jq for yaml & friends (+fast)
    yq-go
    # Terminal multiplexer, required for ghostty since its keybinding functionality as well as tabs sucks
    zellij
    # Better cd
    zoxide
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.hack
    # NOTE: Running the nerdfonts patcher to build takes a while
    apple-fonts.packages.${system}.sf-pro
    apple-fonts.packages.${system}.sf-pro-nerd
    apple-fonts.packages.${system}.sf-mono
    apple-fonts.packages.${system}.sf-mono-nerd
    apple-fonts.packages.${system}.ny
    apple-fonts.packages.${system}.ny-nerd
  ];

  # Set the version of nix we want to use
  # As per the default config template but with pinned versions
  # as upgrading nix versions can't be easily reverted
  nix.package = pkgs.nixVersions.nix_2_34;

  # Keep the store from growing unbounded, generations older than 30d are dropped
  nix.gc.automatic = true;
  nix.gc.options = "--delete-older-than 30d";
  nix.optimise.automatic = true;

  # Write directly into the nix.conf, try to replicate what NixInstaller left there
  # Some discrepancies between installer and NixDarwin
  # @see https://github.com/LnL7/nix-darwin/issues/889#issuecomment-2002505165
  nix.settings = {
    extra-nix-path = "nixpkgs=flake:nixpkgs";
    experimental-features = "nix-command flakes";
    allowed-users = [ "*" ];
  };

  # default shell on catalina
  programs.zsh.enable = true;

  # This property defines the version of nix to use, defaults to something pretty reasonable
  # system.nixpkgsRelease =

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 7;

  # stateVersion >= 5 defaults the build group id to 350, but the nix installer
  # created the nixbld group with 30000 before that change. Changing the real
  # gid requires reinstalling nix, so keep the original.
  ids.gids.nixbld = 30000;

  users.users = {
    gnrsn = {
      home = "/Users/gnrsn";
    };
  };

  homebrew.enable = true;
  # "uninstall"/"check" treat formula deps of casks as extras (e.g. gcloud-cli's python),
  # scripts/brew-cleanup.sh in postActivation does the cleanup instead
  homebrew.onActivation.cleanup = "none";
  # Homebrew 6.0 enforces tap-trust. `brew trust` writes to
  # $XDG_CONFIG_HOME/homebrew/trust.json, but activation runs under
  # `sudo` which scrubs XDG_CONFIG_HOME, so brew falls back to
  # ~/.homebrew/trust.json and treats trusted taps as untrusted.
  # Pass XDG_CONFIG_HOME through so it reads the same trust file.
  homebrew.onActivation.extraEnv = {
    XDG_CONFIG_HOME = "${config.users.users.gnrsn.home}/.config";
  };

  homebrew.taps = [
    # brew services subcommand, I think this is required for nix restart_service to work
    "homebrew/services"
  ];

  homebrew.brews = [
    # TODO: The latest version of autoraise through brew (5.5) just stoppped working for me,
    # reninstalling didnt help, had to remove and install manually
    # {
    #   # Focus follows mouse, essential for multi monitor work
    #   # LATER: The cask versions option for starting at login did not work
    #   name = "dimentium/autoraise/autoraise";
    #   restart_service = "changed";
    # }
    {
      name = "FelixKratz/formulae/sketchybar";
    }
    {
      name = "malpern/tap/sketchybar-toggle";
    }
    {
      name = "neurosnap/tap/zmx";
    }
    {
      # Swift package manager
      name = "cocoapods";
    }
    {
      # Macos disk cleaning util
      name = "mole";
    }
  ];

  homebrew.casks = [
    # Tiling window manager
    "nikitabobko/tap/aerospace"
    # (ex) Browser of choice, RIP
    "arc"
    # OSS Slack
    "block-buzz"
    # Still the best AI(?)
    "chatgpt"
    # I want to try out the experience
    "cursor"
    # Arc 2
    "thebrowsercompany-dia"
    # Access communities
    "discord"
    # Matrix client
    "element"
    # Figma
    "figma"
    # 2.5% global usage but still needed to validate UI
    "firefox"
    # Keyboard remapping
    "hhkb"
    # Access gcloud
    "gcloud-cli"
    # Terminal of choice
    "ghostty"
    # For frontend development
    "google-chrome"
    # Allows automation for dev tasks
    "google-chrome@canary"
    # Modern Keepass UI
    "keepassxc"
    # Mongo DB gui/studio
    "mongodb-compass"
    # Teams
    "microsoft-teams"
    # Block apple music opening on airpods tap
    # https://github.com/tombonez/noTunes
    "notunes"
    # Note-taking app
    "obsidian"
    # Docker desktop alternative
    "orbstack"
    # MacOS command palette (spotlight replacement)
    "raycast"
    # MacOS icon set
    "sf-symbols"
    # I still use this for merge conflicts (ashamed)
    "visual-studio-code"
    # Menu bar toolkit: keep-awake, system monitor, volume mixer
    "vorssaint"
    # Next gen editor
    "zed"
    # Try arc alternative
    "zen"
    # Keybord centric note-taking app
    "zennotes/tap/zennotes"
  ];

  # Uninstall undeclared brew packages, then log exact package versions to git
  # after every switch. Activation runs as root so drop to the primary user, same
  # as nix-darwin does for brew bundle.
  # /run/current-system is only repointed after this hook, hence $systemConfig.
  system.activationScripts.postActivation.text = ''
    echo >&2 "Cleaning up undeclared Homebrew packages..."
    sudo --user=${config.system.primaryUser} --set-home \
      ${config.users.users.gnrsn.home}/dotfiles/scripts/brew-cleanup.sh \
      ${pkgs.writeText "Brewfile" config.homebrew.brewfile}
    echo >&2 "Logging package versions..."
    sudo --user=${config.system.primaryUser} --set-home \
      ${config.users.users.gnrsn.home}/dotfiles/scripts/log-packages.sh "$systemConfig"
  '';

  # Touch id for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # === UI ===

  # Dark mode
  system.defaults.NSGlobalDomain.AppleInterfaceStyle = "Dark";
  system.defaults.NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = false;

  # Show scrollbars
  system.defaults.NSGlobalDomain.AppleShowScrollBars = "Always";

  # === Input

  # LATER: Lessons from fresh install
  # - Disable ctrl+space defaulting to switching input device
  # - Disable spotlight shortcut (makes it hard to start raycast for the first time though?)
  # - Change dictation shortcut from double tapping ctrl to mic icon (idk what button that is)
  # - Spotlight show in menu bar: false
  # - Sound: always show in the menu bar
  # - Remove keyboard shortcuts for mission control
  # - Mission control group windows by application (defaults write com.apple.dock expose-group-apps -bool true)
  # - Disable displays have separate spaces (defaults write com.apple.spaces spans-displays -bool true)
  # - Add shortcut with never-use keybind for "Minimize" to get rid of default cmd+m keybinding, see this comment from Reddit
  #   System Settings -> Accessibility -> Keyboard shortcuts -> App shortcuts -> click plus(+) ->
  #   Application : All Applications, Menu title : Minimize, Keyboard shortcut : any stupid key you won't use. (I set it as ctrl option command m)

  # Control key repeat speed
  # Values based on https://apple.stackexchange.com/questions/261163/default-value-for-nsglobaldomain-initialkeyrepeat
  system.defaults.NSGlobalDomain.InitialKeyRepeat = 15;
  system.defaults.NSGlobalDomain.KeyRepeat = 2;

  # Remap caps to ctrl
  system.keyboard.enableKeyMapping = true;
  system.keyboard.remapCapsLockToControl = true;
  system.keyboard.nonUS.remapTilde = true;
  system.keyboard.userKeyMapping = [ ];

  # Disable press and hold for diacritics.
  # I want to be able to press and hold j and k
  # in VSCode with vim keys to move around.
  system.defaults.NSGlobalDomain.ApplePressAndHoldEnabled = false;

  # Disable swipe left triggering "back"
  system.defaults.NSGlobalDomain.AppleEnableSwipeNavigateWithScrolls = false;

  # Click on scrollbar jumps to where clicked instead of just moving in direction
  system.defaults.NSGlobalDomain.AppleScrollerPagingBehavior = true;

  # Disable clicking on desktop hides all windows
  system.defaults.WindowManager.EnableStandardClickToShowDesktop = false;

  # Disable hot corners, 1 is disabled
  system.defaults.dock.wvous-bl-corner = 1;
  system.defaults.dock.wvous-br-corner = 1;
  system.defaults.dock.wvous-tl-corner = 1;
  system.defaults.dock.wvous-tr-corner = 1;

  # === Dock ===

  # Dock icon size
  system.defaults.dock.tilesize = 16;

  # Hide dock unless hovered
  system.defaults.dock.autohide = true;

  # Prevent re-arranging spaces based on recently used,
  # weird that this option is under dock but w/e
  system.defaults.dock.mru-spaces = false;

  # Least obtrusive IMO
  system.defaults.dock.orientation = "left";

  # Default is null,
  # REVIEW: hopefully this results in none?
  system.defaults.dock.persistent-apps = [ ];

  # I want it to be as empty as possible :P
  system.defaults.dock.show-recents = false;
  system.defaults.dock.static-only = true;

  # Hide menu bar
  system.defaults.NSGlobalDomain._HIHideMenuBar = true;

  # === Finder ===

  # Show file extensions
  system.defaults.finder.AppleShowAllExtensions = true;

  # Sort folders first
  system.defaults.finder._FXSortFoldersFirst = true;

  # Show path in title
  system.defaults.finder._FXShowPosixPathInTitle = true;

  # Breadcrumbs for path
  system.defaults.finder.ShowPathbar = true;

  # Status bar
  system.defaults.finder.ShowStatusBar = true;

  # === Screen capture ===
  system.defaults.screencapture.location = "~/Pictures";
}
