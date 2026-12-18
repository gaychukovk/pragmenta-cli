class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.2.1"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.2.1/pragmenta-darwin-arm64"
      sha256 "5a30efc8aade56b5e8c439a9b7c9ee8c1286786e4960456cb1deb9ce22d0d076"
    else
      url "https://pragmenta.ai/dl/cli/v1.2.1/pragmenta-darwin-amd64"
      sha256 "a3cf22c0d3fcf6b06be978675b372cd747712cd5262f8b5ef4d7ad614a42b71f"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.2.1/pragmenta-linux-arm64"
      sha256 "dc08df36b99db29c714f045b044a2b5c46594d5f230f948bda4f82c05844379e"
    else
      url "https://pragmenta.ai/dl/cli/v1.2.1/pragmenta-linux-amd64"
      sha256 "e98769a30f2bd64a5e011bba17afef5b328f7ed896efb0fe34313ca6bbc3cf75"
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
