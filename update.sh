#!/usr/bin/env bash
# update.sh: points the formula to a release of pqp that is on GitHub.
#
#   ./update.sh          the latest release
#   ./update.sh 0.8.3    that version
#
# It downloads the programs, checks them against SHA256SUMS, packs each one
# as a bottle in bottles/ and writes Formula/pqp.rb. A bottle is the format
# Homebrew unpacks as it is, without asking for the Apple developer tools.
# It does not commit, push or upload. Needs GNU tar, as on Linux.
set -euo pipefail
cd "$(dirname "$0")"

die() { echo "update.sh: $*" >&2; exit 1; }
REPO=https://github.com/flareita/pqp
TAP=https://github.com/flareita/homebrew-tap
fetch() { curl -fsSL --proto '=https' "$@"; }

V=${1:-}
if [ -z "$V" ]; then
  V=$(fetch -o /dev/null -w '%{url_effective}' "$REPO/releases/latest")
  V=${V##*/v}
fi
[[ "$V" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "bad version $V"

W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT
BASE="$REPO/releases/download/v$V"
fetch -o "$W/SHA256SUMS" "$BASE/SHA256SUMS" || die "no release v$V on GitHub"
for n in macos-arm64 macos-x86_64 linux-arm64 linux-x86_64; do
  fetch -o "$W/pqp-$V-$n" "$BASE/pqp-$V-$n" &
done
wait

# The checksum of a program, only when the file downloaded has it.
sum() {
  local want have
  want=$(awk -v f="pqp-$V-$1" '$2 == f { print $1 }' "$W/SHA256SUMS")
  [[ "$want" =~ ^[0-9a-f]{64}$ ]] || die "no checksum for pqp-$V-$1"
  have=$(sha256sum "$W/pqp-$V-$1" 2>/dev/null || shasum -a 256 "$W/pqp-$V-$1")
  [ "${have%% *}" = "$want" ] || die "the checksum of pqp-$V-$1 does not match"
  echo "$want"
}
MA=$(sum macos-arm64) MX=$(sum macos-x86_64) LA=$(sum linux-arm64) LX=$(sum linux-x86_64)

# The formula, with the bottles given or without them.
formula() {
  cat <<RB
# Written by update.sh, change the template there.
class Pqp < Formula
  desc "Post-quantum OpenPGP (RFC 9980) with a GnuPG-style command-line"
  homepage "$REPO"
  license any_of: ["MIT", "Apache-2.0"]
$1
  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "$BASE/pqp-$V-macos-arm64"
      sha256 "$MA"
    end
    on_intel do
      url "$BASE/pqp-$V-macos-x86_64"
      sha256 "$MX"
    end
  end

  on_linux do
    on_arm do
      url "$BASE/pqp-$V-linux-arm64"
      sha256 "$LA"
    end
    on_intel do
      url "$BASE/pqp-$V-linux-x86_64"
      sha256 "$LX"
    end
  end

  def install
    bin.install Dir["pqp-*"].first => "pqp"
    chmod 0755, bin/"pqp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pqp --version")
    ENV["PQP_HOME"] = testpath/"keys"
    ENV["PQP_PASSPHRASE"] = "a password for the test"
    (testpath/"note.txt").write "hello"
    system bin/"pqp", "-c", "note.txt"
    system bin/"pqp", "-d", "-o", "back.txt", "note.txt.pqp"
    assert_equal "hello", (testpath/"back.txt").read
  end
end
RB
}
formula "" >"$W/pqp.rb"

# bottle PROGRAM TAG ARCH OS: packs a program and prints its checksum. The
# same release always gives the same bytes.
rm -rf bottles
mkdir bottles
bottle() {
  local dir="$W/$2/pqp/$V" out="bottles/pqp-$V.$2.bottle.tar.gz"
  mkdir -p "$dir/bin" "$dir/.brew"
  cp "$W/pqp-$V-$1" "$dir/bin/pqp"
  cp "$W/pqp.rb" "$dir/.brew/pqp.rb"
  cat >"$dir/INSTALL_RECEIPT.json" <<JSON
{
  "homebrew_version": "6.0.0",
  "used_options": [],
  "unused_options": [],
  "built_as_bottle": true,
  "poured_from_bottle": false,
  "installed_on_request": true,
  "changed_files": [],
  "time": null,
  "source_modified_time": 0,
  "compiler": "clang",
  "aliases": [],
  "runtime_dependencies": [],
  "source": {
    "tap": "flareita/tap",
    "spec": "stable",
    "versions": { "stable": "$V", "head": null, "version_scheme": 0 }
  },
  "arch": "$3",
  "built_on": { "os": "$4" }
}
JSON
  chmod 644 "$dir/INSTALL_RECEIPT.json" "$dir/.brew/pqp.rb"
  chmod 555 "$dir/bin/pqp"
  chmod 755 "$dir" "$dir/bin" "$dir/.brew" "$W/$2/pqp"
  tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -C "$W/$2" -cf - "pqp/$V" |
    gzip -9n >"$out"
  sha256sum "$out" | cut -d' ' -f1
}
BA=$(bottle macos-arm64 arm64_sequoia arm64 Macintosh)
BX=$(bottle macos-x86_64 sequoia x86_64 Macintosh)
BL=$(bottle linux-arm64 arm64_linux aarch64 Linux)
BM=$(bottle linux-x86_64 x86_64_linux x86_64 Linux)

formula "
  bottle do
    root_url \"$TAP/releases/download/pqp-$V\"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: \"$BA\"
    sha256 cellar: :any_skip_relocation, sequoia:       \"$BX\"
    sha256 cellar: :any_skip_relocation, arm64_linux:   \"$BL\"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  \"$BM\"
  end
" >Formula/pqp.rb
echo "Formula/pqp.rb installs pqp $V, the bottles are in bottles/"
