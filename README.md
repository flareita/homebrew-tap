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

The formula takes the program of the GitHub release for your computer,
Apple silicon, Intel or ARM, and checks its SHA-256. Nothing is compiled.
The macOS programs are not notarized by Apple.

## A new version

Nothing to do. When a release of pqp is published on GitHub, a workflow of
[pqp](https://github.com/flareita/pqp) runs `update.sh` here and pushes the
new version and its checksums. Then the formula is installed and tested on
macOS and Linux.

To do it by hand:

```console
./update.sh           # the latest release, or ./update.sh 0.8.3
git diff              # version and checksums
```
