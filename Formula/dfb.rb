# Rendered by packaging/package-cli.sh and committed to the tap by packaging/release-cli.sh. Edit this template, not the copy in the tap.
class Dfb < Formula
  desc "Send screenshots to the DesignFeedback iPad app and get handwritten feedback back"
  homepage "https://github.com/kyoya1123/homebrew-tap"
  url "https://github.com/kyoya1123/homebrew-tap/releases/download/dfb-v0.1.0/dfb-0.1.0.tar.gz"
  sha256 "9bb6115c75f10ae14ab6648f864e8a5a9c3b59e1e31bbabe8e7fa73cead63582"

  # dfb is TypeScript that Node runs as is (type stripping), which needs Node 23.6 or later.
  depends_on "node"

  def install
    libexec.install Dir["*"]
    (bin/"dfb").write <<~SH
      #!/bin/bash
      exec "#{Formula["node"].opt_bin}/node" "#{libexec}/cli/dfb.ts" "$@"
    SH
    (bin/"dfb").chmod 0755
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/dfb --version").strip
    assert_match "no relay configured", shell_output("DFB_CONFIG=#{testpath}/none.json #{bin}/dfb status 2>&1", 1)
  end
end
