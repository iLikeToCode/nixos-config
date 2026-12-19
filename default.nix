{ pkgs, ... }:
{
  mongodb-compass = pkgs.callPackage ./programs/packages/mongodb-compass.nix { };
}
