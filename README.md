# zip

[Info-ZIP zip](https://infozip.sourceforge.net/Zip.html) as a single self-contained binary, built natively for Linux, macOS, and Windows.

[![CI](https://github.com/unpins/zip/actions/workflows/zip.yml/badge.svg)](https://github.com/unpins/zip/actions)
![Linux](https://img.shields.io/badge/Linux-✓-success?logo=linux&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-✓-success?logo=apple&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-✓-success?logo=windows&logoColor=white)

Part of the [unpins](https://unpins.org) catalog; install it with [`unpin`](https://github.com/unpins/unpin): `unpin install zip`.

## Usage

Run a program with [unpin](https://github.com/unpins/unpin):

```bash
unpin zip -r out.zip dir/
unpin zip --unpin-program=zipnote out.zip
```

To install the programs onto your PATH:

```bash
unpin install zip
```

`unpin install zip` also creates the `zipcloak`, `zipnote`, `zipsplit` commands.

## Man pages

The man pages for `zip`, `zipcloak`, `zipnote` and `zipsplit` are embedded in
the binary; read one with `unpin man zip`, e.g. `unpin man zip zipnote`.

## Build locally

```bash
nix build github:unpins/zip
./result/bin/zip -v
```

Or run directly:

```bash
nix run github:unpins/zip
```

The first invocation will offer to add the [unpins.cachix.org](https://unpins.cachix.org) substituter so most pulls come pre-built.

## Manual download

The [Releases](https://github.com/unpins/zip/releases) page has standalone binaries for manual download.

## Build notes

- Info-ZIP ships four separate executables; here they are one `zip` binary.
  Without the installed commands, run the others as
  `zip --unpin-program=zipnote …` (likewise `zipcloak`, `zipsplit`).
- **Not included:** bzip2 compression (`-Z bzip2`); nixpkgs builds zip without
  bzip2.
- **ZIP64 / large files forced on.** Info-ZIP's `configure` grants large-file
  support only if it can *run* a probe, which a cross build can't, so it is set
  unconditionally (every target has a 64-bit `off_t`).
- **`zip -T`** tests the new archive with the `unzip` this binary carries on
  Linux and macOS, so no `unzip` on the system is used or needed. On Windows it
  runs an `unzip` program from the PATH, as upstream does. `-TT <command>`
  always runs the command given.
- **Windows** is built with Info-ZIP's own MinGW makefile (`win32/makefile.gcc`).
- **Tests:** Info-ZIP zip ships no automated `make check` suite, so there is nothing to wire; the release smoke test runs `zip -v`.

