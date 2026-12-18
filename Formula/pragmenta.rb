class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.0.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-arm64"
      sha256 "dc19bed9932e1dc8a2d311c746db9480e713551b3fe9847b35efd6ed219669d8"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-amd64"
      sha256 "7b4db1b42612ceadd4e0e311bb31a0f079c601ec210a6a1072d7a038a12d0182"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-arm64"
      sha256 "30bed112dc460674aae2c884b1e6a400e9e01815c5965c5be2ef8c2de9c70eb9"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-amd64"
      sha256 "2285bea07d38dfbc7b4dc9b8393c8b202253ff693e437984cb7dbe9ba94492fe"
    end
  end

  def install
    bin.install Dir["pragmenta-*"].first => "prg"
    bin.install_symlink "prg" => "pragmenta"
  end

  def caveats
    <<~EOS
      To pair this machine with your Pragmenta account:
        prg login

      To enable background Remote Control:
        prg daemon install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/prg version")
  end
end
