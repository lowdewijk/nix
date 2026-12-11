{pkgs, ...}: {
  home.packages = [
    pkgs.remmina
    (pkgs.writeShellApplication {
      name = "jumphost-rdp";
      runtimeInputs = with pkgs; [
        coreutils
        openssh
        remmina
      ];
      text = builtins.readFile ./jumphost-rdp.sh;
    })
  ];
}
