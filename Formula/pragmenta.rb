class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.0.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-arm64"
      sha256 "79a7a21d9f2da5d78f0f0b2acfb109325662819b5b09640a0585a7ba914ef70c"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-amd64"
      sha256 "039cad0b0c5dd676e181b1c9f8a3676a39831e597a2265a523dea5efb8da5795"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-arm64"
      sha256 "e81eb2299046de509e8c8c14c7a7af5c99a6d3c7d25939c9237988c40ec3bf19"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-amd64"
      sha256 "c64678b5de5032504d7db6137b1651ae486dd1facddb0389aeb78f36b820ceab"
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
