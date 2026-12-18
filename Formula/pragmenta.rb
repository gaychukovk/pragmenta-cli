class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.2.2"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.2.2/pragmenta-darwin-arm64"
      sha256 "26d3d83f222a5590056234a7ddb51b9d807f6a320591a3128d304e8a2b5b028a"
    else
      url "https://pragmenta.ai/dl/cli/v1.2.2/pragmenta-darwin-amd64"
      sha256 "8dfe9f66f0f0143b9e1a90732fb93c28d6d09df147706fe55e691e5d98a4de26"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.2.2/pragmenta-linux-arm64"
      sha256 "022d9679d027e504c95526db10d2f257548219914e8f28cd106f671e5aa57d1d"
    else
      url "https://pragmenta.ai/dl/cli/v1.2.2/pragmenta-linux-amd64"
      sha256 "d934c980ab4ecc2cd45b56d9cbe152efe756f1bbc8a46beaca0fa537eaaf6e4c"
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
