# Rendered by packaging/package-cli.sh and committed to the tap by packaging/release-cli.sh. Edit this template, not the copy in the tap.
class Dfb < Formula
  desc "Send screenshots to the DesignFeedback app on iPhone or iPad and get handwritten feedback back"
  homepage "https://github.com/kyoya1123/homebrew-tap"
  url "https://github.com/kyoya1123/homebrew-tap/releases/download/dfb-v0.1.4/dfb-0.1.4.tar.gz"
  sha256 "3c1ce550e224a6640df99e5ebe10a8de353c5d16be55ac6112c99a817b69e330"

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
    assert_match "not signed in", shell_output("env -u DFB_URL -u DFB_TOKEN DFB_CONFIG=#{testpath}/none.json #{bin}/dfb status 2>&1", 1)
  end
end
