---
title: Nix profile: packages, PATH and new machines
summary: Command-line tools are one buildEnv in flake.nix, installed with nix profile; the session PATH comes from environment.d; how to upgrade and set up a new machine.
refs: flake.nix, flake.lock, .config/environment.d/10-local-bin.conf, .setup, .setup.d/00_nix, .setup.d/50_nix-profile, .bashrc, .gitignore
---

The repository is the home directory itself: dotfiles are the tracked files, and Nix only provides command-line tools.

## Packages

`flake.nix` exposes `packages.x86_64-linux.default`, a `pkgs.buildEnv` named `cecile` whose `paths` list every tool. `nix profile install` picks `default`, so the whole list is a single profile entry called `cecile`. Versions are pinned by `flake.lock`.

- Install: `nix profile install --priority 6 ~` from a local checkout, or `nix profile install --priority 6 github:cecton/cecile`. The source chosen here is where later upgrades come from.
- After editing the list: `nix profile upgrade cecile`.
- Newer versions: `nix flake update` in `~`, then `nix profile upgrade cecile`, and commit `flake.lock`.
- On a machine installed from GitHub, once the lock is pushed: `nix profile upgrade --refresh cecile`.

## Priority

The flake is installed at priority 6 so that a package installed directly on one machine, which gets the default 5, overrides it: the lower number wins. `nix profile install nixpkgs#bat` therefore needs no flag, and `nix profile remove bat` brings the flake's version back. At equal priorities, Nix refuses the second package that provides the same file. A direct package is not in `flake.lock` and is upgraded by its own name.

Upgrades keep the priority. Installing again with another one adds a second entry, so changing it means `nix profile remove cecile` first, then installing again.

## PATH

`.config/environment.d/10-local-bin.conf` puts `~/.local/bin`, then `~/.nix-profile/bin`, in front of `PATH`. systemd's user manager reads it when it starts, so programs of the session see the tools without going through a shell. A change to that file needs a full logout and login; a new tool in the profile does not.

## New machine

1. Clone the repository as the home directory. This brings the dotfiles, the `PATH` line and any tracked systemd user unit.
2. `.bashrc` runs `~/.setup` in interactive login shells, which runs the executable scripts of `.setup.d`. `00_nix` installs Nix.
3. The `PATH` that `00_nix` gets does not reach the later scripts of the same run, so `50_nix-profile` installs the flake from GitHub at the next login shell. It exits when the profile manifest already has a `cecile` entry.
4. Log out completely and back in.

Packages from the system package manager are not covered. `.gitignore` is `*`, so a new file needs `git add -f`; that includes the link `systemctl --user enable` creates, if the unit has to be enabled on every machine.
