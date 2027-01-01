class Gown < Formula
  desc "Native compiler for Gown with checked ownership and borrowing"
  homepage "https://github.com/tsmvision/gown"
  url "https://github.com/tsmvision/gown/releases/download/go1.27.5/gown-go1.27.5-darwin-arm64.tar.gz"
  version "go1.27.5"
  sha256 "760f822f530848fdc02befd690edf25e9b54fefdc4e1bf209405a5eae75b8dad"
  revision 1

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    # The CLI checks library/gown.version relative to its real executable.
    libexec.install Dir["*"]
    # The original go1.27.5 archive predates the lowercase version flag.
    # Drop the launcher once the release binary handles -v directly.
    (bin/"gown").write <<~SH
      #!/bin/sh
      if [ "$#" -eq 1 ] && [ "$1" = "-v" ]; then
        set -- -V
      fi
      exec "#{libexec}/bin/gown" "$@"
    SH
  end

  test do
    assert_equal "gown version #{version}", shell_output("#{bin}/gown version").strip
    %w[-v -V --version].each do |flag|
      assert_equal "gown #{version}\n", shell_output("#{bin}/gown #{flag} 2>&1")
    end
    assert_match "gown check FILE", shell_output("#{bin}/gown -v extra 2>&1", 1)
    assert_equal version.to_s, (libexec/"library/gown.version").read.strip
    assert_path_exists libexec/"docs/gown-one-page.html"

    (testpath/"answer.gown").write <<~GOWN
      package main
      func bump(n &mut int) {
          *n = *n + 1
      }
      func main() {
          n := 41
          bump(&mut n)
          println(n)
      }
    GOWN
    system bin/"gown", "build", "answer.gown", "-o", "answer"
    assert_equal "42", shell_output("./answer").strip

    (testpath/"moved.gown").write <<~GOWN
      package main
      func main() {
          ch := make(chan []byte, 1)
          data := []byte{65}
          ch <- data
          println(data[0])
      }
    GOWN
    error = shell_output("#{bin}/gown build moved.gown -o rejected 2>&1", 1)
    assert_match "E204", error
    refute_path_exists testpath/"rejected"
  end
end
