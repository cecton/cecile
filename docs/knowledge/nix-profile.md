---
title: Nix profile: packages, PATH and new machines
summary: Command-line tools are one buildEnv in flake.nix, installed with nix profile; the session PATH comes from environment.d; how to upgrade and set up a new machine.
refs: flake.nix, flake.lock, .config/environment.d/10-local-bin.conf, .setup, .setup.d/00_nix, .setup.d/50_nix-profile, .bashrc, .gitignore
---

The repository is the home directory itself: dotfiles are the tracked files, and Nix only provides command-line tools.

## Packages

`flake.nix` exposes `packages.x86_64-linux.default`, a `pkgs.buildEnv` named `cecile` whose `paths` list every tool. `nix profile install` picks `default`, so the whole list is a single profile entry. Versions are pinned by `flake.lock`.

- Install: `nix profile install --priority 6 ~`, which is what the setup script runs. Later upgrades then follow the local checkout, including uncommitted edits to tracked files.
- After editing the list: `nix profile upgrade cecile`.
- Newer versions: `nix flake update` in `~`, then `nix profile upgrade cecile`, and commit `flake.lock`.
- Changes from another machine: `git pull` in `~`, then `nix profile upgrade cecile`.
- On a machine that installed from `github:cecton/cecile`, upgrades follow the pushed `main` instead of `~`: `nix profile upgrade --refresh cecile`. Without `--refresh`, Nix may reuse its cached copy of the branch. The setup script leaves such an entry alone.

An entry installed from a path is named after the directory, so `cecile` in these commands is really the name of the home directory: `/home/alice` gives `alice`. The store path always ends in `-cecile`, the `buildEnv` name, which is why the setup script looks for that.

## No secrets in tracked files

Installing or upgrading from `~` copies every tracked file, with its uncommitted edits, to `/nix/store`, which every user of the machine can read. Untracked files are not copied. A tracked file must therefore never hold a secret, even uncommitted.

## Priority

The flake is installed at priority 6 so that a package installed directly on one machine, which gets the default 5, overrides it: the lower number wins. `nix profile install nixpkgs#bat` therefore needs no flag, and `nix profile remove bat` brings the flake's version back. At equal priorities, Nix refuses the second package that provides the same file. A direct package is not in `flake.lock` and is upgraded by its own name.

Upgrades keep the priority. Installing again with another one adds a second entry, so changing it means `nix profile remove cecile` first, then installing again.

## PATH

`.config/environment.d/10-local-bin.conf` puts `~/.local/bin`, then `~/.nix-profile/bin`, in front of `PATH`. systemd's user manager reads it when it starts, so programs of the session see the tools without going through a shell. A change to that file needs a full logout and login; a new tool in the profile does not.

## New machine

1. Clone the repository as the home directory. This brings the dotfiles, the `PATH` line and any tracked systemd user unit.
2. `.bashrc` runs `~/.setup` in interactive login shells, which runs the executable scripts of `.setup.d`. `00_nix` installs Nix.
3. The `PATH` that `00_nix` gets does not reach the later scripts of the same run, so `50_nix-profile` installs the flake from `~` at the next login shell. It exits when the profile manifest already has a store path ending in `-cecile`.
4. Log out completely and back in.

Packages from the system package manager are not covered. `.gitignore` is `*`, so a new file needs `git add -f`; that includes the link `systemctl --user enable` creates, if the unit has to be enabled on every machine.
