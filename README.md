# Gown for Homebrew

This public tap installs [Gown go1.27.5](https://github.com/tsmvision/gown/releases/tag/go1.27.5) on Apple silicon. The tap contains the Homebrew formula and its tests. The compiler and the [source repository](https://github.com/tsmvision/gown) are maintained separately.

## Install on a Mac

Use a native arm64 Homebrew installation on macOS 26 or later. Install the Apple command line tools for Clang and the linker. The fully qualified install command adds [this tap](https://github.com/tsmvision/homebrew-gown) automatically. It requires no GitHub sign-in.

```sh
brew install tsmvision/gown/gown
gown -v
brew test tsmvision/gown/gown
```

Expect exactly `gown go1.27.5` on one line. The first Homebrew revision adds `-v` as an alias for `-V` while keeping the original release archive intact. Existing installations can run `brew update` and `brew upgrade tsmvision/gown/gown`. The [formula](Formula/gown.rb) checks the archive digest and keeps the compiler, library stamp, manual, examples, manifest and upstream notices together under `libexec`. A small launcher in Homebrew’s bin directory forwards all other arguments unchanged.

The distribution includes the standard library. Version queries do not start a compiler, download packages or require a Go or Rust toolchain. Native builds use Clang, the linker and the SDK from Apple’s command line tools or Xcode. If those are missing, install them with `xcode-select --install`. Use `GOWN_CLANG` only to select a different compiler. Project dependencies use the local paths and exact versions in `gown.mod`.

## Check the installation

```sh
release="$(brew --prefix tsmvision/gown/gown)/libexec"
gown check "$release/examples/counter.gown"
gown run "$release/examples/counter.gown"
```

Expect 40 and 42 on separate lines. The formula test also builds and executes a program that increments a borrowed integer. It checks that a read after sending an owned buffer fails with E204 and produces no executable. The offline manual is at `$release/docs/gown-one-page.html`.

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
