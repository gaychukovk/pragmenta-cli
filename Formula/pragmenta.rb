class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.1.1"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.1.1/pragmenta-darwin-arm64"
      sha256 "c694746a446a64c97d60908544fa12df9a6407911735087a1f14ce1d32f4f390"
    else
      url "https://pragmenta.ai/dl/cli/v1.1.1/pragmenta-darwin-amd64"
      sha256 "993ded7111771e7fa1b1a7b4065fb7b92b925336eb070c386ca70ef757744ed0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.1.1/pragmenta-linux-arm64"
      sha256 "35e280811eff5e00734db4c436876bbc6fc60fb82601356fd57d7cec5293d532"
    else
      url "https://pragmenta.ai/dl/cli/v1.1.1/pragmenta-linux-amd64"
      sha256 "25acdecde7e84ae91e874e19c9e7289edb0f89ade1d4bc9b97576b60bc233e10"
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
