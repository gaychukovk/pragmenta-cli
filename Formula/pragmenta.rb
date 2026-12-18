class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.0.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-arm64"
      sha256 "41c37c3ef5f1c1a983eef883b4c90680d72ada18eaed04d5bbd27892d76fd9dd"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-amd64"
      sha256 "1d86086d3c4c9e79aab7894202fb0394bb89d5c957775627437c0f61d1684345"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-arm64"
      sha256 "770f2eab3e6aefba8d3d254fedaed0b18b3d3edf6623469ead45c8021f6946dd"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-amd64"
      sha256 "7d324046746ebba382726f2e3d63df2ccc1977d69a0b93d7eac34e4d2432d6fd"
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
