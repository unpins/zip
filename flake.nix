{
  description = "Info-ZIP zip as a single self-contained binary";

  nixConfig = {
    extra-substituters = [ "https://unpins.cachix.org" ];
    extra-trusted-public-keys = [ "unpins.cachix.org-1:DDaShjbZ8VvcqxeTcAU3kV9vxZQBlyb7V/uLBHfTynI=" ];
  };

  inputs.unpins-lib.url = "github:unpins/nix-lib";

  # Info-ZIP zip is four separate executables (zip + zipcloak/zipnote/zipsplit),
  # folded by the engine into one `zip` binary with the helpers as aliases.
  # Windows builds Info-ZIP's own MinGW makefile (./mingw.nix).
  outputs = { self, unpins-lib }:
    let
      ulib = unpins-lib.lib;
      programs = [
        { name = "zip"; }
        { name = "zipnote"; }
        { name = "zipcloak"; }
        { name = "zipsplit"; }
      ];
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
      # dispatcher binary from the captured module.bc, Windows included.
      engine = "unpin-llvm";
      multicall = {
        inherit programs;
        windows = true;
      };
      # zip builds no shared lib, so no --disable-shared dance is needed on
      # darwin.
      #
      # unix/configure grants LARGE_FILE_SUPPORT (and with it ZIP64_SUPPORT) only
      # if it can RUN a ./conftest, so the crosses CI cannot execute (ppc64le,
      # riscv64) came out unable to write archives past 4 GiB. musl's off_t is
      # always 64-bit, so the probe's answer is known: set it outright.
      build = pkgs: pkgs.pkgsStatic.zip.overrideAttrs (o: {
        NIX_CFLAGS_COMPILE = (o.NIX_CFLAGS_COMPILE or "") + " -DLARGE_FILE_SUPPORT";
      });
      windowsBuild = import ./mingw.nix { inherit ulib; };
    };
}
