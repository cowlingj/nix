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
            "gocryptfs $1 $2" <<< "$(zenity --password --title 'enter mountpoint password')"
          '';
        };
    })
  ];
}
