#!/bin/sh
# Installs the hemoglyph command, its 10,431 icons and the agent skill, all in your home folder.
#   curl -fsSL https://raw.githubusercontent.com/Abaans/hemoglyph/main/install.sh -o /tmp/hemoglyph.sh && sh /tmp/hemoglyph.sh
# HEMOGLYPH_PREFIX  where to put it, ~/.local unless you say otherwise
# HEMOGLYPH_SKILL=0 leaves your agents alone
set -eu
main() {
  prefix=${HEMOGLYPH_PREFIX:-$HOME/.local}
  case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) kind=macos-arm64 ;;
    Linux-x86_64) kind=linux-x86_64 ;;
    *) echo "hemoglyph: there is no download for $(uname -s) on $(uname -m). Build it from source: https://github.com/Abaans/hemoglyph#install" >&2; exit 1 ;;
  esac
  from=${HEMOGLYPH_FROM:-https://github.com/Abaans/hemoglyph/releases/latest/download}
  file=hemoglyph-$kind.tar.gz
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  echo "Downloading $file"
  curl -fsSL "$from/$file" -o "$tmp/$file"
  curl -fsSL "$from/$file.sha256" -o "$tmp/$file.sha256"
  (cd "$tmp" && if command -v sha256sum >/dev/null 2>&1; then sha256sum -c "$file.sha256"; else shasum -a 256 -c "$file.sha256"; fi) >/dev/null || { echo "hemoglyph: the download does not match its checksum; nothing was installed" >&2; exit 1; }
  tar -xzf "$tmp/$file" -C "$tmp"
  mkdir -p "$prefix/bin" "$prefix/share/hemoglyph"
  # Both are put in place whole: the new library first, then the command that reads it.
  rm -rf "$prefix/share/hemoglyph/library.new" "$prefix/share/hemoglyph/library.old"
  cp -R "$tmp/hemoglyph/share/hemoglyph/library" "$prefix/share/hemoglyph/library.new"
  if [ -d "$prefix/share/hemoglyph/library" ]; then mv "$prefix/share/hemoglyph/library" "$prefix/share/hemoglyph/library.old"; fi
  mv "$prefix/share/hemoglyph/library.new" "$prefix/share/hemoglyph/library"
  rm -rf "$prefix/share/hemoglyph/library.old"
  cp "$tmp/hemoglyph/bin/hemoglyph" "$prefix/bin/hemoglyph.new"
  chmod 755 "$prefix/bin/hemoglyph.new"
  mv "$prefix/bin/hemoglyph.new" "$prefix/bin/hemoglyph"
  echo "Installed Hemoglyph $("$prefix/bin/hemoglyph" --version) in $prefix/bin"
  if [ "${HEMOGLYPH_SKILL:-1}" != 0 ]; then "$prefix/bin/hemoglyph" skill install; fi
  case ":$PATH:" in *":$prefix/bin:"*) ;; *) echo "Add $prefix/bin to your PATH to finish: export PATH=\"$prefix/bin:\$PATH\"" ;; esac
}
main
