# Gown for Homebrew

This public tap installs [Gown](https://github.com/tsmvision/gown) on Apple silicon with macOS 26 or later. It provides a native compiler with checked ownership and borrowing, the [standard library](https://github.com/tsmvision/gown/blob/44d0b3372070187d3358fe5d9facf165750ac522/docs/standard-library.md), examples and an offline manual.

## Install on a Mac

Use native arm64 Homebrew with Xcode or Apple's Command Line Tools for the SDK and linker. If neither is present, run `xcode-select --install` to meet [Homebrew's requirements](https://docs.brew.sh/Installation). No GitHub sign-in or separate tap command is required.

```sh
brew install tsmvision/gown/gown
gown version
gown list std
brew test tsmvision/gown/gown
```

The [formula](Formula/gown.rb) installs [LLVM](https://formulae.brew.sh/formula/llvm) including Clang, Rust for building the compiler, and their required dependencies. Cargo builds offline with the committed lockfile. Gown imports the bundled standard packages without a network connection, Go runtime or additional package settings. The installed compiler does not invoke Rust to build programs.

For `gown build`, `gown run` and `gown test`, the launcher selects `$(brew --prefix llvm)/bin/clang` and discovers the SDK with `xcrun`. An explicit `GOWN_CLANG` or `SDKROOT` takes precedence. No changes to your shell or system compiler are needed.

## Check the installation

`gown version` prints `gown version go1.27.5 darwin/arm64`. Revision 3 follows [Go command conventions](https://github.com/tsmvision/gown/blob/44d0b3372070187d3358fe5d9facf165750ac522/docs/cli.md). The top-level flags `-v`, `-V` and `--version` produce the unknown flag diagnostic and usage on standard error, leave standard output empty and exit with status 2. Use `gown help` or `gown help build` for usage.

```sh
release="$(brew --prefix tsmvision/gown/gown)/libexec"
cat "$release/REVISION"
gown check "$release/examples/counter.gown"
gown run "$release/examples/counter.gown"
gown run "$release/examples/stdlib.gown"
```

The counter prints 40 and 42 on separate lines. The standard library example ends with `ok`. Open `$release/docs/gown-one-page.html` offline. The formula tests cover a broken `clang` first on PATH, an explicit compiler override, and a read after moving a buffer into a channel. The last case must fail with E204 and leave no executable.

Use `gown test "$release/examples/shop"` for the module summary and `gown test -v -run TestQuote "$release/examples/shop"` for a detailed run. The `-v` flag belongs to the test command. The global `gown -v` follows Go's usage error behavior.

## Update or remove

```sh
brew update
brew upgrade tsmvision/gown/gown
brew test tsmvision/gown/gown
```

To register the tap separately, use `brew tap tsmvision/gown`. To remove it, first run `brew uninstall tsmvision/gown/gown` and then `brew untap tsmvision/gown`.

## Source and verification

Revision 3 builds [Gown 44d0b33](https://github.com/tsmvision/gown/commit/44d0b3372070187d3358fe5d9facf165750ac522) from a SHA-256-pinned [source archive](https://github.com/tsmvision/gown/archive/44d0b3372070187d3358fe5d9facf165750ac522.tar.gz). Check the [desktop jobs](https://github.com/tsmvision/gown/actions/runs/53105303414) and [Homebrew installation workflow](.github/workflows/homebrew.yml) for this revision before merging. Keep the compiler and `src` at the same revision. Revisions 1 and 2 used the original [go1.27.5 release](https://github.com/tsmvision/gown/releases/tag/go1.27.5), which remains available unchanged. Intel and Rosetta installations are outside this formula's scope.
