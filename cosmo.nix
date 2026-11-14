# zip for Windows-x86_64 via cosmocc, folded by ./multicall.nix.
{ ulib, winTable }:
pkgs:
import ./multicall.nix { lib = pkgs.lib // ulib; }
  { inherit pkgs winTable; zip = (ulib.cosmoStaticCross pkgs).zip; }
