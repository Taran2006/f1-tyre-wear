# Draws the three charts.

library(tidyverse)


# ---- Chart 1: time lost as each tyre gets older ----

laps <- read.csv("data/model_laps.csv")
wear_by_tyre <- read.csv("results/wear_by_tyre.csv")

# Take the fuel effect out of each lap
laps <- laps %>%
  inner_join(wear_by_tyre, by = "compound") %>%
  mutate(time_lost = gap - start - fuel * lap_number)

print(paste("Laps after the join:", nrow(laps)))

# Average the laps at each tyre age
loss_by_age <- laps %>%
  group_by(compound, tyre_age) %>%
  summarize(laps_averaged = length(time_lost),
            average_loss = mean(time_lost),
            model_loss = mean(wear * tyre_age)) %>%
  filter(laps_averaged >= 100)

tyre_chart <- ggplot(loss_by_age, aes(x = tyre_age, color = compound)) +
  geom_point(aes(y = average_loss), size = 2) +
  geom_line(aes(y = model_loss), linewidth = 1) +
  scale_color_manual(values = c("HARD" = "#555555", "MEDIUM" = "#f2a600", "SOFT" = "#ec4647")) +
  labs(title = "All three tyres get slower as they age, at similar rates",
       subtitle = "Lap time lost compared with a new tyre, with the fuel effect taken out",
       x = "Tyre age (laps)",
       y = "Seconds slower than a new tyre",
       color = "Tyre",
       caption = "Lines come from the model. Each dot averages at least 100 laps. 2026 races, data from OpenF1.") +
  theme_minimal(base_size = 13)

ggsave("charts/tyre_wear.png", tyre_chart, width = 9, height = 5.5, bg = "white")


# ---- Chart 2: tracks ranked by wear ----

wear_by_track <- read.csv("results/wear_by_track.csv")

track_chart <- ggplot(wear_by_track, aes(x = wear, y = reorder(location, wear))) +
  geom_vline(xintercept = 0, color = "#666666") +
  geom_errorbar(aes(xmin = low, xmax = high), width = 0, color = "#84b9f3", linewidth = 1) +
  geom_point(size = 3, color = "#1b64be") +
  labs(title = "Barcelona was the hardest track on tyres in 2026",
       subtitle = "Seconds lost for each lap of tyre age, with the fuel effect taken out",
       x = "Seconds lost per lap of tyre age",
       y = "",
       caption = "Light lines show 95% ranges. São Paulo was partly wet. Kuala Lumpur is left out because\nits tyre records miss pit stops. Data from OpenF1.") +
  theme_minimal(base_size = 13)

ggsave("charts/track_wear.png", track_chart, width = 9, height = 7, bg = "white")


# ---- Chart 3: speed through the fastest laps in Montréal ----

first_place <- read.csv("data/montreal_speed_Antonelli.csv")
second_place <- read.csv("data/montreal_speed_Hamilton.csv")

speed_chart <- ggplot(first_place, aes(x = distance / 1000, y = speed, color = driver)) +
  geom_line(linewidth = 0.9) +
  geom_line(data = second_place, linewidth = 0.9) +
  scale_color_manual(values = c("Antonelli" = "#257de0", "Hamilton" = "#f47230")) +
  labs(title = "Antonelli was faster in the corners, Hamilton on the long straights",
       subtitle = "Speed on the fastest laps of the top two finishers in Montréal",
       x = "Distance around the lap (km)",
       y = "Speed (km/h)",
       color = "Driver",
       caption = "2026 race. Distance is worked out from speed and time. Data from OpenF1.") +
  theme_minimal(base_size = 13)

ggsave("charts/montreal_speed.png", speed_chart, width = 9, height = 5, bg = "white")
