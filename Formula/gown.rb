class Gown < Formula
  desc "Native compiler for Gown with checked ownership and borrowing"
  homepage "https://github.com/tsmvision/gown"
  url "https://github.com/tsmvision/gown/releases/download/go1.27.5/gown-go1.27.5-darwin-arm64.tar.gz"
  version "go1.27.5"
  sha256 "760f822f530848fdc02befd690edf25e9b54fefdc4e1bf209405a5eae75b8dad"
  revision 2

  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on "llvm"

  def install
    # The CLI checks library/gown.version relative to its real executable.
    libexec.install Dir["*"]
    # The original go1.27.5 archive predates the lowercase version flag.
    # Remove the alias once the release binary handles -v directly.
    (bin/"gown").write <<~SH
      #!/bin/sh
      if [ "$#" -eq 1 ] && [ "$1" = "-v" ]; then
        set -- -V
      fi
      case "$1" in
        build|run|test)
          if [ -z "$GOWN_CLANG" ]; then
            export GOWN_CLANG="#{Formula["llvm"].opt_bin}/clang"
          fi
          if [ -z "$SDKROOT" ]; then
            SDKROOT="$(/usr/bin/xcrun --sdk macosx --show-sdk-path)" || exit 1
            export SDKROOT
          fi
          ;;
      esac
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

    # A working build must use the dependency even if PATH has a broken clang.
    assert_path_exists Formula["llvm"].opt_bin/"clang"
    ENV.delete("GOWN_CLANG")
    ENV.delete("SDKROOT")
    decoy = testpath/"decoy/clang"
    decoy.write "#!/bin/sh\nexit 91\n"
    decoy.chmod 0755
    ENV.prepend_path "PATH", decoy.dirname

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

    ENV["GOWN_CLANG"] = decoy.to_s
    error = shell_output("#{bin}/gown build answer.gown -o override 2>&1", 1)
    assert_match "Clang failed (exit status: 91)", error
    refute_path_exists testpath/"override"
  end
end
