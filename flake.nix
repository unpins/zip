{
  description = "Info-ZIP zip as a single self-contained binary";

  nixConfig = {
    extra-substituters = [ "https://unpins.cachix.org" ];
    extra-trusted-public-keys = [ "unpins.cachix.org-1:DDaShjbZ8VvcqxeTcAU3kV9vxZQBlyb7V/uLBHfTynI=" ];
  };

  inputs.unpins-lib.url = "github:unpins/nix-lib";

  # Info-ZIP zip is four separate executables (zip + zipcloak/zipnote/zipsplit);
  # ./multicall.nix post-links them into one `zip` binary with the helpers as
  # argv[0]-dispatch UNPIN_META aliases. Windows goes through Cosmopolitan: the
  # vanilla mingw cross fails because Info-ZIP's unix/Makefile is Unix-only
  # (ttyio.c needs <sys/ioctl.h>), and the official win32 makefile is a separate
  # port; Cosmopolitan libc provides the Unix headers so the unix path builds.
  outputs = { self, unpins-lib }:
    let
      ulib = unpins-lib.lib;
      # The windows fold's whole dispatch table, declared once: ./multicall.nix
      # renders applets.list and the dispatcher from it, `withAliases` announces
      # it, and `multicall.windowsTable` hands the same value to CI. `zip` is in
      # the table because the binary answers to it, which is also what makes a
      # bare `zip.exe` zip instead of listing.
      programs = [
        { name = "zip"; }
        { name = "zipnote"; }
        { name = "zipcloak"; }
        { name = "zipsplit"; }
      ];
      winTable = ulib.multicallTableOf { name = "zip"; inherit programs; };
    in
    ulib.mkStandaloneFlake {
      inherit self;
      name = "zip";
      # `zip -v` lists the compile options; ZIP64_SUPPORT among them is the
      # regression test for the large-file fix below.
      smoke = [ "-v" ];
      smokePattern = "ZIP64_SUPPORT";

      # Build via the unpin-llvm engine + emit a bitcode multicall module. The
      # standalone self-folds zip + zipnote/zipcloak/zipsplit into one
      # dispatcher binary from the captured module.bc; the old ld-r/objcopy
      # fold in ./multicall.nix can't run on the engine's -flto bitcode objects,
      # so it's reserved for the Windows (cosmo) path. Info-ZIP builds four
      # separate real executables, so we list all four programs.
      engine = "unpin-llvm";
      multicall = {
        inherit programs;
        windowsTable = winTable;
      };
      # linux + darwin both self-fold through the engine (bitcode module), like
      # coreutils — no hand-rolled ld-r/objcopy fold (that recipe is ELF-only
      # and doesn't port to Mach-O). Windows still uses ./multicall.nix. zip
      # builds no shared lib, so no --disable-shared dance is needed on darwin.
      #
      # unix/configure grants LARGE_FILE_SUPPORT (and with it ZIP64_SUPPORT) only
      # if it can RUN a ./conftest, so the crosses CI cannot execute (ppc64le,
      # riscv64) came out unable to write archives past 4 GiB. musl's off_t is
      # always 64-bit, so the probe's answer is known: set it outright.
      build = pkgs: pkgs.pkgsStatic.zip.overrideAttrs (o: {
        NIX_CFLAGS_COMPILE = (o.NIX_CFLAGS_COMPILE or "") + " -DLARGE_FILE_SUPPORT";
      });
      windowsBuild = import ./cosmo.nix { inherit ulib winTable; };
    };
}
