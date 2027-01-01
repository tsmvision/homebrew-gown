# Gown for Homebrew

This public tap installs [Gown go1.27.5](https://github.com/tsmvision/gown/releases/tag/go1.27.5) on Apple silicon. The tap contains the Homebrew formula and its tests. The compiler and the [source repository](https://github.com/tsmvision/gown) are maintained separately.

## Install on a Mac

Use native arm64 Homebrew on macOS 26 or later. The command below adds [this tap](https://github.com/tsmvision/homebrew-gown) and installs [LLVM](https://formulae.brew.sh/formula/llvm), including Clang and its required Homebrew dependencies. It requires no GitHub sign-in. The macOS SDK and linker come from Xcode or Apple's Command Line Tools, a [Homebrew prerequisite](https://docs.brew.sh/Installation). If neither is present, run `xcode-select --install` first.

```sh
brew install tsmvision/gown/gown
gown -v
brew test tsmvision/gown/gown
```

Expect exactly `gown go1.27.5` on one line. The first Homebrew revision adds `-v` as an alias for `-V` while keeping the original release archive intact. Existing installations can run `brew update` and `brew upgrade tsmvision/gown/gown`. The [formula](Formula/gown.rb) checks the archive digest and keeps the compiler, library stamp, manual, examples, manifest and upstream notices together under `libexec`. A small launcher in Homebrew’s bin directory forwards all other arguments unchanged.

Starting with Homebrew revision 2, `gown build`, `gown run` and `gown test` select Homebrew's Clang at `$(brew --prefix llvm)/bin/clang` and locate the macOS SDK with `xcrun`. No shell configuration is needed. These defaults apply only to Gown and its child processes. An explicit `GOWN_CLANG` or `SDKROOT` takes precedence. The shell's default `clang` stays unchanged.

The distribution includes the standard library. Version queries skip Clang and SDK discovery. Gown requires no Go or Rust toolchain. Project dependencies use the local paths and exact versions in `gown.mod`.

## Check the installation

```sh
release="$(brew --prefix tsmvision/gown/gown)/libexec"
gown check "$release/examples/counter.gown"
gown run "$release/examples/counter.gown"
```

Expect 40 and 42 on separate lines. The formula test builds a program that increments a borrowed integer with a deliberately broken `clang` first on `PATH`. It also verifies that an explicit compiler override works and that a read after sending an owned buffer fails with E204 and produces no executable. The offline manual is at `$release/docs/gown-one-page.html`.

## Maintain the tap

To register the [tap](https://docs.brew.sh/Taps) separately, run `brew tap tsmvision/gown`. Use the fully qualified name `tsmvision/gown/gown` when installing. For a new version, verify the upstream annotated tag, the Gown commit in the release evidence, the macOS architecture and SHA-256 before editing the URL, version and digest. Test a fresh install on Apple silicon and keep the previous upstream tag intact. A formula-only change to an existing version can use a Homebrew revision.

```sh
brew update
brew upgrade tsmvision/gown/gown
brew test tsmvision/gown/gown
```

To remove this installation, run `brew uninstall tsmvision/gown/gown` followed by `brew untap tsmvision/gown`. This leaves the upstream repository and releases intact.

## Source for this version

- [Gown commit 3704106](https://github.com/tsmvision/gown/commit/3704106c38eabe793b69b228facdca13f73263d0)
- [Three-host verification](https://github.com/tsmvision/gown/actions/runs/53092981273) and [published evidence](https://github.com/tsmvision/gown/releases/download/go1.27.5/evidence.json)
- [Apple silicon checksum](https://github.com/tsmvision/gown/releases/download/go1.27.5/gown-go1.27.5-darwin-arm64.tar.gz.sha256)

The published release is unsigned. Homebrew verifies the exact archive against the pinned SHA-256. Intel and Rosetta installations are outside this formula’s scope.
