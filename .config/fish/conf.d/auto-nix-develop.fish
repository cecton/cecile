if status --is-interactive && type -q nix
	function __find_flake_root
		set -l d (pwd)
		while test "$d" != "/"
			if test -f "$d/flake.nix"
				echo $d
				return 0
			end
			set d (dirname "$d")
		end
		return 1
	end

	function __auto_nix_develop --on-variable PWD
		set -q AUTO_NIX_DISABLE; and return
		set -l root (__find_flake_root); or return
		test -f "$root/.auto-nix"; or return
		status is-command-substitution; and return

		# Prevent entering the same flake twice consecutively (allow recursion otherwise)
		if set -q __AUTO_NIX_LAST_ROOT
			test "$__AUTO_NIX_LAST_ROOT" = "$root"; and return
		end

		#history merge
		#history save
		if test -z "$argv"
			exec env __AUTO_NIX_LAST_ROOT="$root" nix develop "$root" -c fish
		else
			echo "Entering nix develop environment..."
			env __AUTO_NIX_LAST_ROOT="$root" nix develop "$root" -c fish
			echo "Exiting nix develop environment..."
		end
	end

	function __auto_rust_shell --on-variable PWD
		set -q AUTO_NIX_DISABLE; and return
		set -q __AUTO_NIX_LAST_ROOT; and return   # already in any nix shell
		test -f (pwd)/Cargo.toml; or return        # no Cargo.toml in current dir
		test ! -f (pwd)/flake.nix; or return       # skip if project has its own flake
		status is-command-substitution; and return

		set -l rust_shell $HOME/.config/rust-shell
		env __AUTO_NIX_LAST_ROOT="$rust_shell" nix develop path:"$rust_shell" -c fish
	end

	# NOTE: in case the shell starts on it
	# Already inside a nix shell (an Explorer pane, a terminal opened from a
	# devshell): count it as this directory's instead of loading it again.
	if set -q IN_NIX_SHELL; and not set -q __AUTO_NIX_LAST_ROOT
		set -gx __AUTO_NIX_LAST_ROOT (__find_flake_root; or echo $HOME/.config/rust-shell)
	end
	__auto_nix_develop
	__auto_rust_shell
end
