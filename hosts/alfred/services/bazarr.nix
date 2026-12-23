{ config, ... }:
{
  services.bazarr = {
    enable = true;
    group = "services";
    settings = {
      general = {
        allowed_hosts = [
          "alfred.tailnet-0b15.ts.net"
          "localhost"
        ];
        base_url = "/bazarr";
        ip = "::1";
        use_plex = true;
        use_radarr = true;
        use_sonarr = true;
      };
      plex.update_movie_library = true;
      radarr = {
        ip = "localhost";
        port = 7878;
        base_url = "/radarr";
      };
      sonarr = {
        ip = "localhost";
        port = 8989;
        base_url = "/sonarr";
      };
    };
  };

  services.caddy.virtualHosts."alfred.tailnet-0b15.ts.net" = {
    extraConfig = ''
      reverse_proxy /bazarr* http://[::1]:6767
    '';
  };

  environment.persistence."/persist".directories = [
    {
      directory = config.services.bazarr.dataDir;
      inherit (config.services.bazarr) user group;
      mode = "0700";
    }
  ];
}
