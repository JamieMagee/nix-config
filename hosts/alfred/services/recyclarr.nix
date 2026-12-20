let
  animeProfile = {
    trash_id = "20e0fc959f1f1704bed501f23bdae76f"; # [Anime] Remux-1080p
    quality_definition.type = "anime";
    reset_unmatched_scores.enabled = true;
  };
  blurayAndWeb = resolution: [
    { name = "Bluray-${resolution}"; }
    {
      name = "WEB ${resolution}";
      qualities = [
        "WEBDL-${resolution}"
        "WEBRip-${resolution}"
      ];
    }
  ];
  animationQualities =
    resolution:
    [
      { name = "Bluray-${resolution} Remux"; }
    ]
    ++ blurayAndWeb resolution;
  westernAnimation = resolution: trashId: {
    name = "Western Animation - ${resolution}";
    trash_id = trashId;
    # Keep animation size limits, but score releases with the regular Remux + WEB guide.
    quality_definition.type = "anime";
    reset_unmatched_scores.enabled = true;
    qualities =
      (if resolution == "2160p" then animationQualities "2160p" else [ ]) ++ animationQualities "1080p";
  };
  sqp2 = {
    trash_id = "c3933358ba2356bafc41524f81471069";
    name = "SQP-2";
    reset_unmatched_scores.enabled = true;
  };
  movieQualities =
    resolution:
    [
      { name = "Remux-${resolution}"; }
    ]
    ++ blurayAndWeb resolution;
  qualityFirst = sqp2 // {
    name = "Quality First";
    min_upgrade_format_score = 100;
    upgrade = {
      allowed = true;
      until_quality = "Remux-2160p";
      until_score = 10000;
    };
    qualities = movieQualities "2160p" ++ movieQualities "1080p";
  };
  qualityFirst1080p = qualityFirst // {
    name = "Quality First - 1080p";
    upgrade = qualityFirst.upgrade // {
      until_quality = "Remux-1080p";
    };
    qualities = movieQualities "1080p";
  };
  qualityFirstScores = score: [
    {
      inherit (qualityFirst) name;
      inherit score;
    }
    {
      inherit (qualityFirst1080p) name;
      inherit score;
    }
  ];
  animeMovieProfile = {
    name = "Anime - 1080p";
    trash_id = "722b624f9af1e492284c4bc842153a38";
    reset_unmatched_scores.enabled = true;
  };
in
{
  services.recyclarr = {
    enable = true;
    configuration = {
      sonarr = {
        sonarr = {
          base_url = "http://localhost:8989/sonarr";
          api_key = "30077122f1ae42afb8db332021a047d3";
          delete_old_custom_formats = true;
          quality_definition.type = "series";
          quality_profiles = [
            {
              trash_id = "72dae194fc92bf828f32cde7744e51a1";
              name = "WEB-1080p";
              reset_unmatched_scores.enabled = true;
            }
            {
              trash_id = "dfa5eaae7894077ad6449169b6eb03e0"; # WEB-2160p (Alternative)
              name = "WEB-2160p";
              reset_unmatched_scores.enabled = true;
            }
            (westernAnimation "1080p" "fe9470e577c300a5ad9a3274f6d1cdf2")
            (westernAnimation "2160p" "76a5053bdb2d1e4a8f16a69a37d46c12")
            (animeProfile // { name = "Remux-1080p - Anime"; })
            (
              animeProfile
              // {
                name = "Remux-2160p - Anime";
                upgrade = {
                  allowed = true;
                  until_quality = "Bluray-2160p";
                  until_score = 10000;
                };
                qualities = [
                  {
                    name = "Bluray-2160p";
                    qualities = [
                      "Bluray-2160p Remux"
                      "Bluray-2160p"
                    ];
                  }
                  {
                    name = "WEB 2160p";
                    qualities = [
                      "WEBDL-2160p"
                      "WEBRip-2160p"
                      "HDTV-2160p"
                    ];
                  }
                  {
                    name = "Bluray-1080p";
                    qualities = [
                      "Bluray-1080p Remux"
                      "Bluray-1080p"
                    ];
                  }
                  {
                    name = "WEB 1080p";
                    qualities = [
                      "WEBDL-1080p"
                      "WEBRip-1080p"
                      "HDTV-1080p"
                    ];
                  }
                ];
              }
            )
          ];
          custom_formats = [
            {
              trash_ids = [
                "9b27ab6498ec0f31a3353992e19434ca" # DV (w/o HDR fallback)
              ];
              assign_scores_to = [
                {
                  name = "WEB-2160p";
                  score = -10000;
                }
                {
                  name = "WEB-1080p";
                  score = -10000;
                }
                {
                  name = "Western Animation - 1080p";
                  score = -10000;
                }
                {
                  name = "Western Animation - 2160p";
                  score = -10000;
                }
              ];
            }
            {
              trash_ids = [
                "b2550eb333d27b75833e25b8c2557b38" # 10bit
                "418f50b10f1907201b6cfdf881f467b7" # Anime Dual Audio
              ];
              assign_scores_to = [
                {
                  name = "Remux-1080p - Anime";
                  score = 10;
                }
                {
                  name = "Remux-2160p - Anime";
                  score = 10;
                }
              ];
            }
          ];
        };
      };
      radarr = {
        radarr = {
          base_url = "http://localhost:7878/radarr";
          api_key = "fae2f154e5d84f1ab49dd050f903cc90";
          delete_old_custom_formats = true;
          quality_definition.type = "sqp-uhd";
          quality_profiles = [
            sqp2
            qualityFirst
            qualityFirst1080p
            animeMovieProfile
          ];
          custom_formats = [
            {
              trash_ids = [
                "caa37d0df9c348912df1fb1d88f9273a" # HDR10+ Boost
                "b337d6812e06c200ec9a2d3cfa9d20a7" # DV Boost
              ];
              assign_scores_to = [
                { inherit (sqp2) name; }
                { inherit (qualityFirst) name; }
                { inherit (qualityFirst1080p) name; }
              ];
            }
            {
              trash_ids = [
                "923b6abef9b17f937fab56cfcf89e1f1" # DV (w/o HDR fallback)
              ];
              assign_scores_to = qualityFirstScores (-10000);
            }
            {
              trash_ids = [
                "2899d84dc9372de3408e6d8cc18e9666" # x264
              ];
              assign_scores_to = qualityFirstScores 0;
            }
            {
              trash_ids = [
                "a5d148168c4506b55cf53984107c396e" # 10bit
                "4a3b087eea2ce012fcc1ce319259a3be" # Anime Dual Audio
              ];
              assign_scores_to = [
                {
                  inherit (animeMovieProfile) name;
                  score = 10;
                }
              ];
            }
          ];
        };
      };
    };
  };

  environment.persistence."/persist".directories = [
    "/var/lib/recyclarr"
  ];
}
