#!/usr/bin/env bash
# update.sh: points the formula to a release of pqp that is on GitHub.
#
#   ./update.sh          the latest release
#   ./update.sh 0.8.3    that version
#
# It downloads the programs, checks them against SHA256SUMS and writes
# Formula/pqp.rb. It does not commit or push.
set -euo pipefail
cd "$(dirname "$0")"

die() { echo "update.sh: $*" >&2; exit 1; }
REPO=https://github.com/flareita/pqp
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

cat >"$W/pqp.rb" <<RB
# Written by update.sh, change the template there.
class Pqp < Formula
  desc "Post-quantum OpenPGP (RFC 9980) with a GnuPG-style command-line"
  homepage "$REPO"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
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
mv "$W/pqp.rb" Formula/pqp.rb
echo "Formula/pqp.rb installs pqp $V"
