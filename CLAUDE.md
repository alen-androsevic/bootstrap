# bootstrap

One public script, `mac.sh`, that takes a bare Mac to the private repo
`alen-androsevic/mac-init` (cloned into `~/.dotfiles`) and runs its `install.sh`.
All setup logic lives in that repo; this one only gets it onto the machine.

- `mac.sh` runs under macOS's `/bin/bash` 3.2 before anything else is installed:
  no bash 4 features, nothing but what a bare Mac ships.
- People run it as `bash -c "$(curl -fsSL …/main/mac.sh)"`, so `main` must
  stay the last line: a cut-off download then runs nothing.
- It is public: no secrets, tokens, 1Password references or hostnames in it.
- Check with `shellcheck mac.sh` and `bash mac.sh --help`.

## MIG

Skin: alen (in the terminal: the theme's own colours, no accent)
