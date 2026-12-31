{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cargo-firstpage = {
      url = "github:cecton/cargo-firstpage";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vkframegen.url = "github:cecton/vkframegen";
    yfood.url = "github:cecton/yfood";
  };
  outputs = {self, nixpkgs, llm-agents, cargo-firstpage, vkframegen, yfood}: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [ llm-agents.overlays.shared-nixpkgs ];
    };
  in {
    packages.${system}.default = pkgs.buildEnv {
      name = "cecile";
      paths = [
        cargo-firstpage.packages.${system}.default
        vkframegen.packages.${system}.default
        yfood.packages.${system}.default
        pkgs.llm-agents.claude-code
        pkgs.llm-agents.opencode
        pkgs.android-tools
        pkgs.bat
        pkgs.cargo-temp
        pkgs.cargo-watch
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
        pkgs.xsel
        pkgs.yt-dlp
      ];
    };
  };
}
