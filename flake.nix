{
  description = "JetKVM Mini ESP32-P4 firmware";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      ui = pkgs.callPackage ./nix/ui.nix { };
      firmware = board: pkgs.callPackage ./default.nix { inherit board ui; };
    in
    {
      packages.x86_64-linux = rec {
        inherit ui;
        ethernet = firmware "ethernet";
        wifi = firmware "wifi";
        default = ethernet;
      };
    };
}
