class Gown < Formula
  desc "Native compiler for Gown with checked ownership and borrowing"
  homepage "https://github.com/tsmvision/gown"
  url "https://github.com/tsmvision/gown/archive/44d0b3372070187d3358fe5d9facf165750ac522.tar.gz"
  version "go1.27.5"
  sha256 "e6a5e64e2ea59a463a0102da50ce05ffa66a5bb254553b5ee95c9c38db31156b"
  revision 3

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on "llvm"

  def install
    ENV["CARGO_TARGET_DIR"] = buildpath/"target"
    system "cargo", "build", "--release", "--locked", "--offline", "--package", "gown"
    (libexec/"bin").install "target/release/gown"
    libexec.install "VERSION", "src", "docs", "examples", "upstream"
    (libexec/"tests").install "tests/pass", "tests/fail", "tests/stdlib"
    (libexec/"REVISION").write "#{File.basename(stable.url, ".tar.gz")}\n"
    (libexec/"library/gown.version").write "#{version}\n"
    # Keep the Go-style argument parser in the compiler.
    (bin/"gown").write <<~SH
      #!/bin/sh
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
    assert_equal "gown version #{version} darwin/arm64\n", shell_output("#{bin}/gown version 2>&1")
    help = shell_output("#{bin}/gown help")
    %w[-v -V --version].each do |flag|
      expected = "flag provided but not defined: #{flag.sub(/\A--/, "-")}\n#{help}"
      assert_equal expected, shell_output("#{bin}/gown #{flag} 2>&1", 2)
    end
    assert_equal File.basename(stable.url, ".tar.gz"), (libexec/"REVISION").read.strip
    assert_equal version.to_s, (libexec/"VERSION").read.strip
    assert_equal version.to_s, (libexec/"library/gown.version").read.strip
    assert_path_exists libexec/"docs/gown-one-page.html"
    assert_path_exists libexec/"src/gown.mod"
    packages = shell_output("#{bin}/gown list std").lines.map(&:chomp)
    %w[encoding/base32 sort hash/crc32 math/bits unicode/utf16].each { |pkg| assert_includes packages, pkg }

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
    assert_equal "ok\n", shell_output("#{bin}/gown run #{libexec}/examples/stdlib.gown").lines.last
    assert_equal "ok\n", shell_output("#{bin}/gown run #{libexec}/tests/pass/go-bits-div.gown")
    shop = libexec/"examples/shop"
    assert_match %r{\Aok  \tdemo/shop\t\d+\.\d{3}s\n\z}, shell_output("#{bin}/gown test #{shop}")
    details = shell_output("#{bin}/gown test -v -run TestQuote #{shop}")
    assert_match "=== RUN   TestQuote\n10\n20\n21\n30\n31\n--- PASS: TestQuote (", details
    assert_match "\nPASS\nok  \tdemo/shop\t", details
    assert_equal "illegal base32 data at input byte 8\nok\n",
                 shell_output("#{bin}/gown run #{libexec}/tests/pass/go-base32.gown")
    error = shell_output("#{bin}/gown build -o invalid #{libexec}/tests/fail/base32-short.gown 2>&1", 1)
    assert_match "E104", error
    refute_path_exists testpath/"invalid"
    system bin/"gown", "build", "-o", "answer", "answer.gown"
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
