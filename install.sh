#!/bin/sh
# Installs VoiceHub, or updates it. It downloads the app from the releases on GitHub, checks it against SHA256SUMS.txt
# before opening it, and only then puts it in the Applications folder. It never asks for a password.
#
#   curl -fsSL https://raw.githubusercontent.com/guidodr27/VoiceHub/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/guidodr27/VoiceHub/main/install.sh | sh -s -- --version 4.0
set -eu

FROM=${VOICEHUB_FROM:-https://github.com/guidodr27/VoiceHub/releases}
VER=latest
DEST=
OPEN=1

say() { printf '%s\n' "$*"; }
die() { printf 'voicehub: %s\n' "$*" >&2; exit 1; }
usage() {
  cat <<'U'
usage: install.sh [options]
  --version VER  install this version (default: the latest)
  --dir DIR      put the app here (default: /Applications, or ~/Applications)
  --no-open      do not open the app at the end
  -h, --help     show this help
U
}
get() { curl --proto '=https' --tlsv1.2 -fsSL --retry 3 --connect-timeout 20 "$@"; }

main() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --version) [ $# -gt 1 ] || die "--version needs a number"; VER=$2; shift 2 ;;
      --dir) [ $# -gt 1 ] || die "--dir needs a folder"; DEST=$2; shift 2 ;;
      --no-open) OPEN=0; shift ;;
      -h|--help) usage; exit 0 ;;
      *) usage >&2; die "unknown option: $1" ;;
    esac
  done

  [ "$(uname -s)" = Darwin ] || die "VoiceHub is an app for the Mac."
  # an Intel shell on an Apple chip also counts
  [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ] || die "VoiceHub needs a Mac with an Apple chip (M1 or later)."
  os=$(sw_vers -productVersion)
  [ "${os%%.*}" -ge 26 ] || die "VoiceHub needs macOS 26 or later. This Mac has macOS $os."

  if [ "$VER" = latest ]; then
    base=$FROM/latest/download
  else
    case "$VER" in ""|*[!0-9.]*|.*|*.|*..*) die "not a version number: $VER" ;; esac
    base=$FROM/download/v$VER
  fi

  if [ -z "$DEST" ]; then
    if [ -w /Applications ]; then DEST=/Applications; else DEST=$HOME/Applications; fi
  fi
  mkdir -p "$DEST"
  DEST=$(cd "$DEST" && pwd)
  app=$DEST/VoiceHub.app
  [ ! -L "$app" ] || die "$app is a link: move it away first."
  if pgrep -f "^$app/Contents/MacOS/VoiceHub" >/dev/null 2>&1; then
    die "VoiceHub is open. Quit it from its icon in the menu bar, then run this again."
  fi

  tmp=$(mktemp -d)
  new=$DEST/.VoiceHub-new-$$.app
  old=$DEST/.VoiceHub-old-$$.app
  finish() {
    hdiutil detach -quiet "$tmp/disk" >/dev/null 2>&1 || true
    # stopped halfway: the app that was there comes back
    if [ -e "$old" ] && [ ! -e "$app" ]; then mv "$old" "$app"; fi
    rm -rf "$tmp" "$new"
  }
  trap finish EXIT
  trap 'exit 1' HUP INT TERM

  # the checksums of a release name the one disk image it holds
  get --max-filesize 1000000 -o "$tmp/sums" "$base/SHA256SUMS.txt" || die "cannot download the checksums of version $VER from GitHub"
  [ "$VER" != latest ] || VER=$(awk '$2 ~ /^VoiceHub-[0-9.]+\.dmg$/ { sub(/^VoiceHub-/, "", $2); sub(/\.dmg$/, "", $2); print $2; exit }' "$tmp/sums")
  file=VoiceHub-$VER.dmg
  say "VoiceHub $VER: downloading..."
  want=$(awk -v f="$file" '$2 == f { print $1 }' "$tmp/sums")
  case "$want" in *[!0-9a-f]*) die "the checksums are not readable" ;; esac
  [ ${#want} -eq 64 ] || die "there is no version $VER"
  get --max-filesize 200000000 -o "$tmp/$file" "$base/$file" || die "cannot download $file"
  have=$(shasum -a 256 "$tmp/$file" | awk '{ print $1 }')
  [ "$have" = "$want" ] || die "the download does not match its checksum: nothing was installed"

  mkdir "$tmp/disk"
  hdiutil attach -quiet -nobrowse -readonly -mountpoint "$tmp/disk" "$tmp/$file" || die "cannot open $file"
  codesign --verify --strict "$tmp/disk/VoiceHub.app" 2>/dev/null || die "the app is damaged: nothing was installed"
  cp -R "$tmp/disk/VoiceHub.app" "$new"

  # the old app leaves only when the new one is ready beside it
  if [ -e "$app" ]; then mv "$app" "$old"; fi
  mv "$new" "$app" || die "cannot write in $DEST"
  rm -rf "$old"

  say "Installed: $app"
  say "To remove it, move it to the Trash. Voices and models are in ~/Library/Application Support/VoiceHub"
  if [ "$OPEN" = 1 ]; then open "$app"; fi
}

# everything is inside a function, so a download cut in half runs nothing
main "$@"
