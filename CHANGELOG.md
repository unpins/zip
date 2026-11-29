# Changelog

## [Unreleased]

### Changed

- Windows: built with Info-ZIP's own MinGW port instead of Cosmopolitan.

### Fixed

- Linux and macOS: `zip -T` tests the archive with the unzip inside this
  binary. It used to run an `unzip` program through the shell and failed
  without one.
- The ppc64le and riscv64 binaries now have ZIP64 and large-file support
  (`zip -v` lists `ZIP64_SUPPORT`); before, they could not create archives or
  entries past 4 GiB.

## [3.0-2] - 2026-09-26

### Fixed

- On Windows, `--unpin-program=zipnote` (and `zipcloak`, `zipsplit`) now selects
  that program. The previous binary rejected the option outright; only the
  installed command names worked.
