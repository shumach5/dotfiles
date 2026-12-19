{ config, pkgs, username, homeDirectory, ... }:

{
  # Specify the macOS username.
  home.username = username;
  home.homeDirectory = homeDirectory;
  # Compatibility baseline; keep this when updating Home Manager.
  home.stateVersion = "23.11";
  
  # Manage Git and shell configuration
  imports = [ 
    ./home-manager/git.nix
    ./home-manager/zsh.nix
  ];
  
  # Make repository scripts, including switch, available in the shell.
  home.sessionPath = [ "${homeDirectory}/dotfiles/bin" ];

  # Packages managed by programs.* modules do not need to be listed again.
  home.packages = with pkgs; [
    gh
    htop
    slack
    cowsay
    fzf
    kubectx
    kubectl
    jq
    wget
    neovim
    python3
    zsh-fzf-tab
  ];
}
