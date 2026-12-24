# Written by update.sh, change the template there.
class Pqp < Formula
  desc "Post-quantum OpenPGP (RFC 9980) with a GnuPG-style command-line"
  homepage "https://github.com/flareita/pqp"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    root_url "https://github.com/flareita/homebrew-tap/releases/download/pqp-0.8.2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3813807cf60c5d6406699f7a4e2fe3baa2f7dcb2013d6795ab8df907492b07d0"
    sha256 cellar: :any_skip_relocation, sequoia:       "895801415d3b2021ee62947965eb06287a54b333215edb961f65d8d6c3b5f4ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "91ce32309d67befa702586714078a8c41f5f941ae48194000dbf62e251042b80"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "8fbb0a1ef6cbed5f5d3778aefb7d4cecf7accee0ab2d39c5c78a5499a07fe308"
  end

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/flareita/pqp/releases/download/v0.8.2/pqp-0.8.2-macos-arm64"
      sha256 "e988e63a2dd93d1df113a7bce384267df9c15a1a50a5758c1cab67041a93572c"
    end
    on_intel do
      url "https://github.com/flareita/pqp/releases/download/v0.8.2/pqp-0.8.2-macos-x86_64"
      sha256 "2447aed9312e26a9130d872bb873c257fd38801f0d0369554112cb5704dd41a9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/flareita/pqp/releases/download/v0.8.2/pqp-0.8.2-linux-arm64"
      sha256 "28895f5e7cb75729eba39ea3a42f1259ea6be1bde3067de03b571aead037bf7a"
    end
    on_intel do
      url "https://github.com/flareita/pqp/releases/download/v0.8.2/pqp-0.8.2-linux-x86_64"
      sha256 "4dbc92d30277918417c3516af15c00675979c999b9f4faaa87ca89a91b8e0d8c"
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
