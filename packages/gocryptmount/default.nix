{
  nixpkgs.overlays = [
    (final: prev: {
      gocryptmount =
        with final;
        writeShellApplication {
          name = "gocryptmount";
          runtimeInputs = [
            gocryptfs
            zenity
          ];
          text = ''
            ${gocryptfs}/bin/gocryptfs "$1" "$2" <<< "$(${zenity}/bin/zenity --password --title 'enter mountpoint password')"
          '';
        };
    })
  ];
}
