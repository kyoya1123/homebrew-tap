# Rendered by packaging/package-cli.sh and committed to the tap by packaging/release-cli.sh. Edit this template, not the copy in the tap.
class Dfb < Formula
  desc "Send screenshots to the DesignFeedback app on iPhone or iPad and get handwritten feedback back"
  homepage "https://github.com/kyoya1123/homebrew-tap"
  url "https://github.com/kyoya1123/homebrew-tap/releases/download/dfb-v0.5.4/dfb-0.5.4.tar.gz"
  sha256 "adf756bbde04bc0bdaece43d229480deafcb051db8188dcdb6622eb2f13e220a"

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
    # The WebP encoder loads only when a PNG is pushed, so a missing vendor file would pass the lines above.
    script = <<~JS
      const { pngToWebp } = await import("#{libexec}/cli/src/webp.ts");
      const { deflateSync } = await import("node:zlib");
      const u32 = (n) => [n >>> 24, (n >>> 16) & 255, (n >>> 8) & 255, n & 255];
      const crc = (b) => { let c = ~0; for (const x of b) { c ^= x; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; } return ~c >>> 0; };
      const chunk = (t, b) => { const tb = [...Buffer.from(t), ...b]; return [...u32(b.length), ...tb, ...u32(crc(tb))]; };
      const png = new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10, ...chunk("IHDR", [...u32(2), ...u32(2), 8, 2, 0, 0, 0]),
        ...chunk("IDAT", [...deflateSync(Buffer.alloc(14))]), ...chunk("IEND", [])]);
      const webp = await pngToWebp(png);
      process.stdout.write(webp ? String.fromCharCode(...webp.subarray(8, 12)) : "none");
    JS
    assert_equal "WEBP", shell_output("#{Formula["node"].opt_bin}/node --input-type=module -e '#{script}'").strip
  end
end
