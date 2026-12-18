class Pragmenta < Formula
  desc "Pragmenta CLI — terminal AI agent & encrypted Remote Control daemon"
  homepage "https://pragmenta.ai"
  version "1.2.0"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.2.0/pragmenta-darwin-arm64"
      sha256 "acc4f616fbc52099018f44f5e2a7f0cfbcd59ed579a2806c28d065dc92ce1ccf"
    else
      url "https://pragmenta.ai/dl/cli/v1.2.0/pragmenta-darwin-amd64"
      sha256 "fa3012cf3bd986da9ea45de06adc96fd9a74019e18d8e3980ef6fcba579470af"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://pragmenta.ai/dl/cli/v1.2.0/pragmenta-linux-arm64"
      sha256 "0cc7bedde9ee7e33abee7e1068576543099fa97383873dcd774ae41287776b49"
    else
      url "https://pragmenta.ai/dl/cli/v1.2.0/pragmenta-linux-amd64"
      sha256 "bffad2989cad024db4e08d941905604dc52fb36f983cc82a27bd451957d7a5d3"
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
