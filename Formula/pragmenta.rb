class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.3.1"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.3.1/pragmenta-darwin-arm64"
      sha256 "7572fadc29e4302f83815be0590b866e091d5a241fdf69e9c80cbd9e0b009c35"
    else
      url "https://pragmenta.ai/dl/cli/v1.3.1/pragmenta-darwin-amd64"
      sha256 "9765788ea8a68cdaecb73402c79537dd50d86ec71ac2179a95a3275cbb6471e3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.3.1/pragmenta-linux-arm64"
      sha256 "261ae13cf435be82642a8209fc0146653775dbfe9e3b7c087e471265dcf61b4d"
    else
      url "https://pragmenta.ai/dl/cli/v1.3.1/pragmenta-linux-amd64"
      sha256 "f9326248ea5eae6a9efa1b90b106cae80c9627ed61f6c19da1b067712d5f82a6"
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
