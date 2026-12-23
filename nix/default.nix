{
  mkDerivation,
  base,
  containers,
  lib,
  megaparsec,
  text,
  time,
  wai,
  wai-app-static,
  warp,
  websockets,
}:
mkDerivation {
  pname = "mfds-server";
  version = "0.1.0";
  src = ./..;
  isLibrary = true;
  isExecutable = true;
  libraryHaskellDepends = [
    base containers megaparsec text time wai wai-app-static warp
    websockets
  ];
  executableHaskellDepends = [
    base containers megaparsec text time wai wai-app-static warp
    websockets
  ];
  
  homepage = "https://github.com/dixonary/mfds-server#readme";
  description = "A Chat server for the Message from Deep Space game";
  license = "unknown";
  mainProgram = "mfds-server";
}
