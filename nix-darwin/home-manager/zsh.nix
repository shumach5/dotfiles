{ config, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      # Directory navigation
      ".." = "cd .."; 
      
      # Kubernetes shortcuts
      kctx = "kubectx";
      kns = "kubens";

      python = "python3";

      vim = "nvim";

      # Nix shortcuts
      switch = "darwin-rebuild switch";
    };
    initContent = ''
      # Refresh flake inputs before each switch; stop if the update fails.
      darwin-rebuild() {
        if [[ "$1" != switch ]]; then
          command darwin-rebuild "$@"
          return $?
        fi

        local flake="$HOME/dotfiles/nix-darwin#jinarashi"
        local -a rebuild_args=("$@")
        local -i i has_flake=0
        for (( i = 2; i <= $#; i++ )); do
          case "''${argv[i]}" in
            --flake)
              if (( i == $# )); then
                print -u2 -- "--flake requires a value"
                return 1
              fi
              flake="''${argv[i+1]}"
              has_flake=1
              (( i++ ))
              ;;
            --flake=*)
              flake="''${argv[i]#--flake=}"
              has_flake=1
              ;;
          esac
        done
        if (( ! has_flake )); then
          rebuild_args+=(--flake "$flake")
        fi

        nix flake update --flake "''${flake%%#*}" || return $?
        command darwin-rebuild "''${rebuild_args[@]}" --sudo
      }

      # integrate fzf with z command
      # https://github.com/junegunn/fzf/wiki/Examples#integration-with-z
      # https://github.com/ohmyzsh/ohmyzsh/issues/11282 (Replacing _z with zshz is needed)
      unalias z 2> /dev/null
      z() {
        [ $# -gt 0 ] && zshz "$*" && return
        cd "$(zshz -l 2>&1 | fzf --height 40% --nth 2.. --reverse --inline-info +s --tac --query "''\${*##-*}'" | sed 's/^[0-9,.]* *//')"
      }

      # fbr - checkout git branch
      # https://github.com/junegunn/fzf/wiki/Examples
      fbr() {
        local branches branch
        branches=$(git --no-pager branch -vv) &&
        branch=$(echo "$branches" | fzf +m) &&
        git checkout $(echo "$branch" | awk '{print $1}' | sed "s/.* //")
      }

      # source fzf-tab
      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh

      # fzf key bindings for command history search
      source <(fzf --zsh)

      # Enable Starship theme
      eval "$(starship init zsh)"
    '';
    oh-my-zsh = {
      enable = true;
      plugins = [ "z" "git" "kubectl" "kubectx" "sudo" "dirhistory"];
    };
  };
  programs.starship = {
    settings = {
      add_newline = true;
    };
  };
}
