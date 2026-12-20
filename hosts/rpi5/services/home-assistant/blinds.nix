{ lib, ... }:
{
  services.home-assistant.config = {
    cover = [
      {
        platform = "group";
        name = "All blinds";
        entities = [
          "cover.living_room_big_shade"
          "cover.living_room_small_shade"
          "cover.kitchen_shade"
          "cover.bedroom_big_shade"
          "cover.bedroom_small_shade"
          "cover.office_shade"
          "cover.bathroom_big_shade"
          "cover.bathroom_small_shade"
          "cover.upstairs_hallway_shade"
        ];
      }
      {
        platform = "group";
        name = "Downstairs blinds";
        entities = [
          "cover.living_room_big_shade"
          "cover.living_room_small_shade"
          "cover.kitchen_shade"
        ];
      }
      {
        platform = "group";
        name = "Upstairs blinds";
        entities = [
          "cover.bedroom_big_shade"
          "cover.bedroom_small_shade"
          "cover.office_shade"
          "cover.bathroom_big_shade"
          "cover.bathroom_small_shade"
          "cover.upstairs_hallway_shade"
        ];
      }
      {
        platform = "group";
        name = "Bedroom blinds";
        entities = [
          "cover.bedroom_big_shade"
          "cover.bedroom_small_shade"
        ];
      }
      {
        platform = "group";
        name = "Bathroom blinds";
        entities = [
          "cover.bathroom_big_shade"
          "cover.bathroom_small_shade"
        ];
      }
    ];

    scene = [
      {
        name = "Downstairs blinds daytime";
        icon = "mdi:blinds";
        entities = {
          "cover.living_room_big_shade" = {
            current_position = 2;
            state = "open";
          };
          "cover.living_room_small_shade" = {
            current_position = 2;
            state = "open";
          };
          "cover.kitchen_shade" = {
            current_position = 100;
            state = "open";
          };
        };
      }
      {
        name = "Upstairs blinds daytime";
        icon = "mdi:blinds";
        entities =
          lib.genAttrs
            [
              "cover.office_shade"
              "cover.bathroom_big_shade"
              "cover.bathroom_small_shade"
              "cover.upstairs_hallway_shade"
            ]
            (_: {
              current_position = 100;
              state = "open";
            });
      }
      {
        name = "Morning blinds";
        icon = "mdi:blinds";
        entities =
          lib.genAttrs
            [
              "cover.bathroom_big_shade"
              "cover.bathroom_small_shade"
              "cover.upstairs_hallway_shade"
            ]
            (_: {
              current_position = 100;
              state = "open";
            });
      }
    ];

    automation = [
      {
        alias = "Set daytime blinds when no-one is home";
        id = "set_daytime_blinds_no_one_home";
        description = "Apply the daytime blind scenes while the house is empty and the sun is up, before 6 PM.";
        triggers = [
          {
            trigger = "state";
            entity_id = "zone.home";
            to = "0";
            for = {
              minutes = 1;
            };
          }
          {
            trigger = "sun";
            event = "sunrise";
          }
          {
            trigger = "homeassistant";
            event = "start";
          }
        ];
        conditions = [
          {
            condition = "state";
            entity_id = "zone.home";
            state = "0";
          }
          {
            condition = "state";
            entity_id = "sun.sun";
            state = "above_horizon";
          }
          {
            condition = "time";
            before = "18:00:00";
          }
        ];
        actions = [
          {
            action = "scene.turn_on";
            target = {
              entity_id = [
                "scene.downstairs_blinds_daytime"
                "scene.upstairs_blinds_daytime"
              ];
            };
          }
        ];
      }
      {
        alias = "Close blinds at sunset";
        id = "close_blinds_sunset";
        description = "Close most blinds at 6 PM on late-sunset days, then close every blind at sunset.";
        triggers = [
          {
            trigger = "sun";
            event = "sunset";
            id = "sunset";
          }
          {
            trigger = "time";
            at = "18:00:00";
            id = "six_pm";
          }
        ];
        actions = [
          {
            choose = [
              {
                conditions = [
                  {
                    condition = "trigger";
                    id = "sunset";
                  }
                ];
                sequence = [
                  {
                    action = "cover.close_cover";
                    target = {
                      entity_id = "cover.all_blinds";
                    };
                  }
                ];
              }
              {
                conditions = [
                  {
                    condition = "trigger";
                    id = "six_pm";
                  }
                  {
                    condition = "state";
                    entity_id = "sun.sun";
                    state = "above_horizon";
                  }
                ];
                sequence = [
                  {
                    action = "cover.close_cover";
                    target = {
                      entity_id = [
                        "cover.living_room_big_shade"
                        "cover.living_room_small_shade"
                        "cover.bedroom_big_shade"
                        "cover.bedroom_small_shade"
                        "cover.office_shade"
                      ];
                    };
                  }
                ];
              }
            ];
          }
        ];
      }
      {
        alias = "Open blinds in the morning";
        id = "open_blinds_morning";
        triggers = [
          {
            trigger = "time";
            at = "sensor.kat_pixel_8a_next_alarm";
            id = "kat";
          }
          {
            trigger = "time";
            at = "sensor.jamie_pixel_8a_next_alarm";
            id = "jamie";
          }
          # Android sometimes advances the next alarm sensor a few seconds
          # before the alarm rings, which cancels the time trigger above.
          {
            trigger = "state";
            entity_id = "sensor.kat_pixel_8a_next_alarm";
            id = "kat";
          }
          {
            trigger = "state";
            entity_id = "sensor.jamie_pixel_8a_next_alarm";
            id = "jamie";
          }
        ];
        conditions = [
          {
            condition = "template";
            value_template = ''
              {{ trigger.platform != 'state' or (
                   trigger.from_state is not none and
                   trigger.from_state.state != trigger.to_state.state and
                   as_datetime(trigger.from_state.state) is not none and
                   (as_datetime(trigger.from_state.state) - now()).total_seconds() | abs < 90) }}'';
          }
          {
            condition = "or";
            conditions = [
              {
                condition = "and";
                conditions = [
                  {
                    condition = "trigger";
                    id = "jamie";
                  }
                  {
                    condition = "zone";
                    entity_id = "person.jamie";
                    zone = "zone.home";
                  }
                ];
              }
              {
                condition = "and";
                conditions = [
                  {
                    condition = "trigger";
                    id = "kat";
                  }
                  {
                    condition = "zone";
                    entity_id = "person.kat";
                    zone = "zone.home";
                  }
                ];
              }
            ];
          }
        ];
        actions = [
          {
            action = "scene.turn_on";
            target = {
              entity_id = "scene.morning_blinds";
            };
          }
        ];
      }
    ];
  };
}
