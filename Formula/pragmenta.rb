class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.1.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.1.0/pragmenta-darwin-arm64"
      sha256 "2c1b2f9f70ed136a79eefc804f959e4438bd6804011008c56648718ddfd436e3"
    else
      url "https://pragmenta.ai/dl/cli/v1.1.0/pragmenta-darwin-amd64"
      sha256 "3368f6c6f4e5359ee0779cf3345a38f641c45e2fdfdd4fef51ac9f9c9c2196c5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.1.0/pragmenta-linux-arm64"
      sha256 "6f50a001d0f198fb80327135a14f7b5a60aa384cc0ab0266b8b91b30f1e9ad6b"
    else
      url "https://pragmenta.ai/dl/cli/v1.1.0/pragmenta-linux-amd64"
      sha256 "511a5964d0cb13f57e0f9dbaa436d84ce81c7b756a1959a4e2a42ecac164cb28"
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
