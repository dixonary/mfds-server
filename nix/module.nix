{ config, lib, pkgs, ... } : let
  cfg = config.services.dscr-server;
  namedSubmodules = func: lib.types.attrsOf (lib.types.submodule func);
in {
  options.services.dscr-server = lib.mkOption {
    type = namedSubmodules ({ config, ... } : {
      options = {
        enable = lib.mkEnableOption "Enable this server ";
        package = lib.mkOption {
          type = lib.types.package;
          description = "The package to use for the server";
          default = pkgs.haskellPackages.callPackage ./default.nix { };
        };
        frontend = lib.mkOption {
          type = lib.types.package;
          description = ''
            The derivation containing the frontend's `public` directory  
          '';
        };
        websocket = {
          port = lib.mkOption {
            type = lib.types.nullOr lib.types.int;
            description = ''
              Port on which to expose the websocket endpoint
              If null, the websocket server will not be available
            '';
            default = 3101;
          };
          publicAddress = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            description = ''
              The public address of this websocket.
              Used when connecting to the web app not through localhost
            '';
          };
        };
        webApp = {
          port = lib.mkOption {
            type = lib.types.nullOr lib.types.int;
            description = ''
              Port on which to expose the websocket endpoint
              If null, the web app will not be available
            '';
            default = 3100;
          };
        };
        additionalConfig = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          description = ''
            Additional service config
          '';
          default = {};
        };
      };

      config = lib.mkIf config.enable {      
        frontend = lib.mkDefault (pkgs.callPackage ./frontend.nix {
          inherit (config.websocket) port publicAddress;
        });
      };
    });
    description = "Configuration of Deep Space Communication Relay SystemD services";
    default = {};
  };

  config = let
    enabled = lib.filterAttrs (name: server: server.enable) cfg;
    mkDefinition = name: server: lib.recursiveUpdate {
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
   
      serviceConfig = rec {
        ExecStart = "${server.package}/bin/mfds-server";
        WorkingDirectory = "/var/public/dscr-server-${name}";
        BindPaths="${server.frontend}/public:${WorkingDirectory}/public";
      };

      environment = {
        WEB_APP_PORT = lib.toString server.webApp.port;
        WEBSOCKET_SERVER_PORT = lib.toString server.websocket.port;
      };
    } server.additionalConfig;

    mkService = name: server: { name = "dscr-server-${name}"; value = mkDefinition name server; };
    getServicePkgs = server: [ server.package server.frontend ];
    enabledServers = lib.attrValues enabled;
    getPkgs = servers: lib.map (getServicePkgs) servers;
  in {
    systemd.services = lib.mapAttrs' (mkService) enabled;

    environment.systemPackages = lib.concatLists (getPkgs enabledServers);
  };
}
