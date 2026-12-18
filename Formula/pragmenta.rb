class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.0.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-arm64"
      sha256 "617ba484645f41646151bd01d78816e6a701a4bc4e922a35f6012b326a80111a"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-amd64"
      sha256 "54a664bb26264253df72b0d0b5782f6bf746c639e56330889910f983d608b907"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-arm64"
      sha256 "95b510c12c2b5693fbc100eaae86dcac452ab0e7469607ab8a8366b02f3f9abd"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-amd64"
      sha256 "379a2d6c5d201833f929a6969b3a5e9f6fa1dc8fe57dd6f2b35fbcbb8c2122eb"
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
