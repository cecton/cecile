{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Mirror of https://codeberg.org/viperML/nix-maid
    nix-maid.url = "git+https://code.overheid.nl/DAWO/mirror-nix-maid";
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vkframegen.url = "github:cecton/vkframegen";
    yfood.url = "github:cecton/yfood";
  };
  outputs = {self, nixpkgs, nix-maid, llm-agents, vkframegen, yfood}: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [ llm-agents.overlays.shared-nixpkgs ];
    };
  in {
    packages.${system}.default = nix-maid pkgs {
      # nix-maid configuration
      packages = [
        vkframegen.packages.${system}.default
        yfood.packages.${system}.default
        pkgs.llm-agents.claude-code
        pkgs.llm-agents.opencode
        pkgs.android-tools
        pkgs.bat
        pkgs.cargo-temp
        pkgs.cargo-watch
        pkgs.dmenu
        pkgs.dust
        pkgs.eza
        pkgs.github-cli
        pkgs.imagemagick
        pkgs.jq
        pkgs.neovim
        pkgs.nodejs
        pkgs.paru
        pkgs.ripgrep
        pkgs.pv
        pkgs.rtk
        pkgs.sox
        pkgs.tig
        pkgs.tmux
        pkgs.vbindiff
        pkgs.vorbis-tools
        pkgs.xmodmap
        pkgs.xsel
        pkgs.yt-dlp
      ];
      file.home.".config/environment.d/05-nix-profile.conf".text = ''
        PATH="$HOME/.nix-profile/bin:''${PATH}"
      '';
    };
  };
}
