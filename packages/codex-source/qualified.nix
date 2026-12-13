{ system }:
let
  # The patched Codex version is unchanged. Reuse its qualified build
  # inputs so a rolling system update does not trigger a Rust/V8 rebuild.
  source = builtins.fetchTree {
    type = "github";
    owner = "nixos";
    repo = "nixpkgs";
    rev = "d5cc6833999746cffdfe0598f7bc801a57b887a9";
    narHash = "sha256-Wpz/7x/YWnDIBu7yj6ixe8j6fIMsidd9Y+o1PqPF3iM=";
  };
  pkgs = import source {
    inherit system;
    config.allowUnfree = true;
  };
in
pkgs.callPackage ./. { }
