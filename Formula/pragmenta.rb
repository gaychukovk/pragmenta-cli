class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.3.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.3.0/pragmenta-darwin-arm64"
      sha256 "07031068c6994087c35d01d438fa565687d127611fb60f271d85c2c1a3a7ff5f"
    else
      url "https://pragmenta.ai/dl/cli/v1.3.0/pragmenta-darwin-amd64"
      sha256 "73f1b3b76f628510e425f4231f60ed253d5c3e272eb4f3f4d350876f6024242b"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.3.0/pragmenta-linux-arm64"
      sha256 "94424330d53dba59eafeef6625f5bb217a61e03d47ea5deb0ee123977b1d183a"
    else
      url "https://pragmenta.ai/dl/cli/v1.3.0/pragmenta-linux-amd64"
      sha256 "262f7da8896ce6b582ced9fc35ce0db2dbf48d0587a80c607b3189a6deadc2d7"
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
