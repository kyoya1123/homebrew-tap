# Rendered by packaging/package-cli.sh and committed to the tap by packaging/release-cli.sh. Edit this template, not the copy in the tap.
class Dfb < Formula
  desc "Send screenshots to the DesignFeedback app on iPhone or iPad and get handwritten feedback back"
  homepage "https://github.com/kyoya1123/homebrew-tap"
  url "https://github.com/kyoya1123/homebrew-tap/releases/download/dfb-v0.2.1/dfb-0.2.1.tar.gz"
  sha256 "2bc5c8b6be3954c8db07e91a3602a3606d86ad483d5505bbe61a7afa377a0abd"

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
    system "git", "init", "-q", testpath/"repo"
    cd testpath/"repo" do
      system bin/"dfb", "init", "--no-login"
      assert_path_exists testpath/"repo/.claude/skills/design-feedback/SKILL.md"
    end
    assert_match "not signed in", shell_output("env -u DFB_URL -u DFB_TOKEN DFB_CONFIG=#{testpath}/none.json #{bin}/dfb status 2>&1", 1)
  end
end
