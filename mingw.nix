# zip for windows-x86_64 through Info-ZIP's own MinGW makefile
# (win32/makefile.gcc), with nixpkgs' patches. Its four programs are folded
# into one binary by the engine, as on the other targets.
{ entryUnzip }:
pkgs:
let
  cross = pkgs.pkgsCross.mingwW64;
  prefix = cross.stdenv.hostPlatform.config;
in
cross.stdenv.mkDerivation {
  pname = "zip";
  inherit (pkgs.zip) version src;
  patches = pkgs.zip.patches ++ [
    ./patches/mingw-windows-h-before-cr.patch
    ./patches/mingw-fseeki64.patch
    ./patches/unzip-inprocess.patch
  ];

  strictDeps = true;
  enableParallelBuilding = true;
  dontConfigure = true;

  # crc_i386.S/match.S are 32-bit x86: build the C versions (NO_ASM) on x86_64.
  makefile = "win32/makefile.gcc";
  makeFlags = [
    "CC=${prefix}-gcc"
    "RC=${prefix}-windres"
    "CRCA_O=" "CRCAUO=" "OBJA="
    "LOCAL_ZIP=-DNO_ASM"
  ];
  # The makefile links with `-o$@`; the engine's link capture (which feeds the
  # fold) reads only the separated `-o <file>`.
  preBuild = ''
    makeFlagsArray+=("LDFLAGS=-o \$@ -s")
  '';
  # As on the other targets: zip.o again with the entry only the fold defines.
  postBuild = ''
    rm -f zip.o
    make -f win32/makefile.gcc $makeFlags "''${makeFlagsArray[@]}" \
      LOCAL_ZIP="-DNO_ASM -DUNPIN_ENTRY_UNZIP=${entryUnzip}" zip.o
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin zip.exe zipcloak.exe zipnote.exe zipsplit.exe
    install -Dm644 -t $out/share/man/man1 man/zip.1 man/zipcloak.1 man/zipnote.1 man/zipsplit.1
    runHook postInstall
  '';

  passthru = { pname = "zip"; inherit (pkgs.zip) version; };
}
