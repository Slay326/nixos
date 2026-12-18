let
  aliases = {
    nano = "nvim";
    vi = "nvim";
    vim = "nvim";
    ls = "exa";
    top = "htop";
    grep = "rg";
    weather = "curl wttr.in/Wiesbaden";
    lolcat = "clolcat";
    neofetch = "fastfetch";
    qt-automotive = "nix develop $HOME/nixos#qt-automotive";
    devCLion = "nix develop -c bash -lc 'setsid -f clion >/dev/null 2>&1'";
    # Windows uses a separate ESP, so systemd-boot cannot discover it as an
    # auto-windows entry. UEFI BootNext preserves the same one-shot semantics.
    winboot = ''
      entry="$(
        sudo efibootmgr | awk '
          /^Boot[[:xdigit:]]{4}\*? Windows Boot Manager([[:space:]]|$)/ {
            id = $1
            sub(/^Boot/, "", id)
            sub(/\*$/, "", id)
            count++
          }
          END {
            if (count != 1) {
              print "expected exactly one Windows Boot Manager entry" > "/dev/stderr"
              exit 1
            }
            print id
          }
        '
      )" && sudo efibootmgr -n "$entry" && sudo systemctl reboot
    '';
  };
in
  {pkgs, ...}: {
    programs.bash = {
      enable = true;
      enableCompletion = true;
      shellAliases = aliases;
    };

    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      enableCompletion = true;
      syntaxHighlighting = {
        enable = true;
      };
      oh-my-zsh = {
        plugins = ["git" "sudo" "docker"];
      };
      shellAliases = aliases;
    };

    programs.fish.enable = true;
    programs.nushell.enable = true;

    # smarter cd command
    programs.zoxide = {
      enable = true;
      options = ["--cmd cd"];
    };

    programs.direnv.enable = true;
    programs.direnv.nix-direnv.enable = true;
  }
