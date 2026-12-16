# bootstrap

`mac.sh` sets up a bare Mac from the private repo `alen-androsevic/mac-init`: Homebrew, `gh`, a GitHub login in the browser, a clone into `~/.dotfiles`, then that repo's `install.sh`.

## Use

Run in Terminal, as an administrator account:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/alen-androsevic/bootstrap/main/mac.sh)"
```

Piping it into bash (`curl … | bash`) leaves no terminal for the password and the GitHub login, and the script exits with an error.

## Steps

| Step | Does | Skipped when |
| --- | --- | --- |
| Password | Asks for the Mac password with `sudo -v` and keeps it valid until the script exits, `install.sh` included. | `sudo` needs no password. |
| Homebrew | Installs Homebrew with `NONINTERACTIVE=1`. Homebrew installs the Command Line Tools, which include `git`. | `brew` is in `/opt/homebrew` or `/usr/local`. |
| GitHub | `brew install gh`, then `gh auth login --web`: the one-time code is on the clipboard, Enter opens github.com. Then `gh auth setup-git`. | `gh` is installed and logged in to github.com. |
| Clone | `git clone https://github.com/alen-androsevic/mac-init.git ~/.dotfiles` | `~/.dotfiles/.git` exists. |
| Install | Runs `~/.dotfiles/install.sh`. | Never. |

A second run on a finished Mac repeats only the `install.sh` run.

Re-running on a set-up Mac, `install.sh` replaced by a stub:

```text
==> Password
  ok     administrator access for this run

==> Homebrew
  ok     Homebrew already installed

==> GitHub
  ok     gh already installed
  ok     gh is logged in

==> Clone
  ok     /Users/alen/.dotfiles is already a clone, left as it is

==> Handing over to /Users/alen/.dotfiles/install.sh
```

## Options

| Option | Does |
| --- | --- |
| `-h`, `--help` | Prints what the script does and the command to run it. |

`bash -c` passes no arguments to the script on its own. Add them after a placeholder for `$0`:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/alen-androsevic/bootstrap/main/mac.sh)" mac.sh --help
```

```text
Sets up a bare Mac: Homebrew, gh, a GitHub login, the clone of alen-androsevic/mac-init
into /Users/alen/.dotfiles, then its install.sh.

  bash -c "$(curl -fsSL https://raw.githubusercontent.com/alen-androsevic/bootstrap/main/mac.sh)"
```

`NO_COLOR` set, or output that is not a terminal: no colour.

## Errors

| Message | Fix |
| --- | --- |
| `this needs a terminal to ask for your password and GitHub login` | Run the `bash -c "$(curl …)"` command from [Use](#use), not `curl … \| bash`. |
| `run it as yourself, not as root or with sudo` | Run it without `sudo`. |
| `no administrator access` | Sign in with an administrator account. |
| `~/.dotfiles exists and is not a git clone` | `mv ~/.dotfiles ~/.dotfiles.old` |
| `could not clone alen-androsevic/mac-init` | Log in with a GitHub account that can read the repo: `gh auth login --web` |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Done, `install.sh` included. |
| `1` | One of the errors above. |
| `2` | Unknown option. |
| `130` | Stopped with Ctrl-C. |
| other | The exit code of the step that failed: the Homebrew installer, `brew`, `gh` or `install.sh`. |
