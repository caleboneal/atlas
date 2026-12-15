{
  description = "A minimal Zig development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    zig-overlay = {
      url = "github:mitchellh/zig-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zig-overlay }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ zig-overlay.overlays.default ];
          };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              zigpkgs."0.17.1"
              qemu
              OVMF.fd
              limine-full
              xorriso
              mtools
            ];

            shellHook = ''
              export OVMF_CODE="${pkgs.OVMF.fd}/FV/OVMF_CODE.fd"
              export OVMF_VARS="${pkgs.OVMF.fd}/FV/OVMF_VARS.fd"
              export LIMINE_SHARE="${pkgs.limine-full}/share/limine"
            '';
          };
        });
    };
}
