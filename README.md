# Homebrew tap

[pqp](https://github.com/flareita/pqp), post-quantum OpenPGP with a
GnuPG-style command line, for Homebrew on macOS and Linux.

```console
brew install flareita/tap/pqp     # install
brew upgrade flareita/tap/pqp     # update
brew uninstall pqp                # remove, your keys in ~/.pqp stay
```

That is all you need. How to use it is in the
[README of pqp](https://github.com/flareita/pqp#everyday-use).

## What it installs

The program of the GitHub release for your computer, Apple silicon, Intel or
ARM, packed as a Homebrew bottle. Nothing is compiled and Homebrew checks its
SHA-256. It needs macOS 15 or newer. The macOS programs are not notarized by
Apple.

## A new version

Nothing to do. When a release of pqp is published on GitHub, a workflow of
[pqp](https://github.com/flareita/pqp) starts the one of this repository. It
makes the bottles, installs them on macOS without the Apple developer tools
and on Linux. The formula changes only when every test passes.

To do it by hand:

```console
gh workflow run release.yml -f version=0.8.3
```

`./update.sh` alone makes the formula and the bottles in this folder.
