class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.0.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-arm64"
      sha256 "f659596190a05a2dcc64c8346261d3185b1ffee555464e48674505558ce5b7f9"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-darwin-amd64"
      sha256 "e2b7a392d9efb87b426b7ab046f273f2ce2f1ec02e53c64e63ac749b4db235a3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-arm64"
      sha256 "8cb8683c34aff161bc695a71ad9c5c1b7a0cdaec7092fe8adae6f0cb453f4547"
    else
      url "https://pragmenta.ai/dl/cli/v1.0.0/pragmenta-linux-amd64"
      sha256 "86e9248ee91354b15fefae731930cb3205bb6a35df1f0c144dae3fcdc801bf99"
    end
  end

  def install
    bin.install Dir["pragmenta-*"].first => "pragmenta"
  end

  def caveats
    <<~EOS
      To pair this machine with your Pragmenta account:
        pragmenta login

      To enable background Remote Control:
        pragmenta daemon install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pragmenta version")
  end
end
