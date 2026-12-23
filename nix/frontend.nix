{
  lib,
  stdenvNoCC,
  port ? 3101, # local websocket port to connect to
  publicAddress ? "wss://dscr-relay.dixonary.co.uk", # public address of websocket to connect to when not using localhost
}:

stdenvNoCC.mkDerivation {
  name = "dscr-frontend";
  src = ./../public;
  version = "0.1.0";

  patchPhase = ''
    substituteInPlace mfds.js --replace-fail \
      "wss://dscr-relay.dixonary.co.uk" \
      "${lib.toString publicAddress}"

    substituteInPlace mfds.js --replace-fail \
      "ws://localhost:3101" \
      "ws://localhost:${lib.toString port}"
  '';

  buildPhase = ''
    mkdir -p $out/public
    cp -r * $out/public
  '';

  homepage = "https://github.com/dixonary/mfds-server#readme";
  description = "Frontend for the Chat server for the Message from Deep Space game";
  license = "unknown";
}
