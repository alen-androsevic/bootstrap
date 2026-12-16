#!/bin/bash
# Sets up a bare Mac from alen-androsevic/mac-init, a private repo: Homebrew,
# gh, a GitHub login in the browser, the clone into ~/.dotfiles, then its
# install.sh. Nothing needs to be installed first.
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/alen-androsevic/bootstrap/main/mac.sh)"
#
# Safe to re-run: each step skips what is already there.
#
# Everything sits in main, called on the last line: when the download breaks
# off, bash gets no call and runs nothing.

REPO=alen-androsevic/mac-init
DEST=$HOME/.dotfiles
URL=https://raw.githubusercontent.com/alen-androsevic/bootstrap/main/mac.sh

if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
  bold=$'\033[1m' dim=$'\033[2m' red=$'\033[31m' green=$'\033[32m' reset=$'\033[0m'
else
  bold='' dim='' red='' green='' reset=''
fi

step() { printf '\n%s==> %s%s\n' "$bold" "$1" "$reset"; }
ok()   { printf '  %sok%s     %s\n' "$green" "$reset" "$1"; }
info() { printf '  %s%s%s\n' "$dim" "$1" "$reset"; }
fail() {
  printf '  %serror%s  %s\n' "$red" "$reset" "$1" >&2
  shift
  local line
  for line in "$@"; do printf '         %s\n' "$line" >&2; done
  exit 1
}

have() { command -v "$1" >/dev/null 2>&1; }

# Puts Homebrew on this shell's PATH: /opt/homebrew on Apple Silicon, /usr/local
# on Intel.
brew_shellenv() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $brew ]]; then eval "$("$brew" shellenv bash)"; return 0; fi
  done
  return 1
}

# The password is asked for once and kept fresh until this script exits, which
# is after install.sh: that one then finds it granted and does not ask again.
SUDO_LOOP=
stop_sudo_loop() { [[ -n $SUDO_LOOP ]] && kill "$SUDO_LOOP" 2>/dev/null; SUDO_LOOP=; return 0; }

main() {
  set -euo pipefail

  case "${1:-}" in
    "") ;;
    -h|--help)
      printf 'Sets up a bare Mac: Homebrew, gh, a GitHub login, the clone of %s\n' "$REPO"
      printf 'into %s, then its install.sh.\n\n' "$DEST"
      # shellcheck disable=SC2016 # printed as is, for copying
      printf '  bash -c "$(curl -fsSL %s)"\n' "$URL"
      exit 0 ;;
    *) printf 'unknown option: %s (try --help)\n' "$1" >&2; exit 2 ;;
  esac

  [[ $(uname -s) == Darwin ]] || fail "this sets up a Mac, and this is $(uname -s)"
  [[ $EUID -ne 0 ]] || fail "run it as yourself, not as root or with sudo"
  # Piped into bash, stdin is the script itself: nothing could ask for the
  # password or the GitHub login.
  [[ -t 0 ]] || fail "this needs a terminal to ask for your password and GitHub login" \
    "run it like this, not piped into bash:" \
    "bash -c \"\$(curl -fsSL $URL)\""

  trap stop_sudo_loop EXIT
  trap 'stop_sudo_loop; exit 130' INT TERM

  step "Password"
  if ! sudo -n -v 2>/dev/null; then
    info "Homebrew, Nix and some apps install system-wide. Your Mac password, once:"
    sudo -v || fail "no administrator access" "sign in with an administrator account, then run this again"
  fi
  ( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) \
    </dev/null >/dev/null 2>&1 &
  SUDO_LOOP=$!
  ok "administrator access for this run"

  step "Homebrew"
  if have brew || brew_shellenv; then
    ok "Homebrew already installed"
  else
    # It installs the Command Line Tools too, which brings git. NONINTERACTIVE
    # skips its "Press RETURN" prompt; the password is already granted.
    info "Installing Homebrew and the Command Line Tools: several minutes"
    NONINTERACTIVE=1 /bin/bash -c \
      "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    brew_shellenv || fail "Homebrew installed, but no brew in /opt/homebrew or /usr/local"
    ok "Homebrew"
  fi

  step "GitHub"
  if have gh; then
    ok "gh already installed"
  else
    brew install gh
    ok "gh"
  fi
  if gh auth status --hostname github.com >/dev/null 2>&1; then
    ok "gh is logged in"
  else
    info "The one-time code is on your clipboard. Press Enter, then paste it in the browser."
    gh auth login --hostname github.com --web --clipboard --git-protocol https --skip-ssh-key
    ok "gh is logged in"
  fi
  # Makes gh git's credential helper, so the clone and later pulls over https work.
  gh auth setup-git --hostname github.com

  step "Clone"
  if [[ -d $DEST/.git ]]; then
    ok "$DEST is already a clone, left as it is"
  elif [[ -e $DEST ]]; then
    fail "$DEST exists and is not a git clone" "move it aside, then run this again:  mv $DEST $DEST.old"
  else
    # https, whatever protocol gh was set to: a fresh Mac has no SSH key.
    git clone "https://github.com/$REPO.git" "$DEST" || fail "could not clone $REPO" \
      "is this GitHub account allowed to read it?  gh auth status"
    ok "$DEST"
  fi

  step "Handing over to $DEST/install.sh"
  "$DEST/install.sh"
}

main "$@"
