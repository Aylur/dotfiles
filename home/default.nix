{
  pkgs,
  config,
  ...
}: let
  home = config.home.homeDirectory;
  dotfiles = "${home}/Projects/dotfiles";

  ln = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in {
  imports = [
    ./home-manager/browser.nix
    ./home-manager/dconf.nix
    ./home-manager/packages.nix
  ];

  xdg.configFile = {
    "environment.d/env.conf".source = ln "home/env.conf";
    "tmux".source = ln "home/tmux";
    "nvim".source = ln "home/nvim";
    "umbriel".source = ln "home/umbriel";
    "ghostty".source = ln "home/ghostty";
    "nushell/config.nu".source = ln "home/nushell/config.nu";

    "nushell/autoload/vendor.nu".text = let
      scripts = "${pkgs.nu_scripts}/share/nu_scripts";
    in ''
      source ${scripts}/modules/formats/from-env.nu
      source ${scripts}/modules/formats/to-ini.nu
    '';

    "gtk-3.0/bookmarks".text = ''
      file://${home}/Projects
      file://${home}/Work
      file://${home}/Desktop
      file://${home}/Downloads
      file://${home}/Documents
      file://${home}/.config Config
      file://${home}/Vault
      file://${home}/Pictures
      file://${home}/Music
      file://${home}/Videos
    '';

    "git/config".text = pkgs.lib.generators.toGitINI {
      core.editor = "nvim";
      core.pager = "bat";
      color.ui = true;
      credential.helper = "store";
      github.user = "Aylur";
      push.autoSetupRemote = true;
      pull.rebase = true;
      user.email = "k.demeter@protonmail.com";
      user.name = "Aylur";
    };
  };

  home.file = {
    ".local/bin/lorem".source = ln "home/scripts/lorem.nu";
    ".local/bin/screenshot".source = ln "/home/scripts/screenshot.nu";
    ".local/bin/blocks".source = ln "/home/scripts/blocks.nu";
    ".local/bin/gjsx".source = ln "/home/scripts/gjsx.nu";

    ".local/share/flatpak/overrides/global".text = let
      dirs = [
        "/nix/store:ro"
        "xdg-config/gtk-3.0:ro"
        "xdg-config/gtk-4.0:ro"
        "${config.xdg.dataHome}/icons:ro"
      ];
    in ''
      [Context]
      filesystems=${builtins.concatStringsSep ";" dirs}
    '';
  };

  xdg.desktopEntries = {
    "nvim" = {
      name = "NeoVim";
      comment = "Edit text files";
      icon = "nvim";
      exec = "xterm -e nvim %F";
      categories = ["TerminalEmulator"];
      terminal = false;
      mimeType = ["text/plain"];
    };
    "vim" = {
      name = "Vim";
      noDisplay = true;
    };
  };
}
