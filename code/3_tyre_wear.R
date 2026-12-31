# Measures how fast tyres wear out, for each tyre and for each track.

library(tidyverse)
set.seed(2026)

laps <- read.csv("data/clean_laps.csv")

# Kuala Lumpur has only 2 drivers with a full tyre record
laps <- laps %>%
  filter(location != "Kuala Lumpur")

# Compare each lap with the driver's median lap in the same race
laps <- laps %>%
  group_by(location, driver) %>%
  mutate(median_lap = median(lap_duration)) %>%
  mutate(gap = lap_duration - median_lap)

# Drop laps more than 7% slower than the median
laps <- laps %>%
  filter(gap <= 0.07 * median_lap)

print(paste("Laps in the models:", nrow(laps)))


# ---- Wear for each tyre ----

tyres <- c("SOFT", "MEDIUM", "HARD")
tracks <- unique(laps$location)

number_of_laps <- c()
age_alone <- c()
start <- c()
wear <- c()
fuel <- c()
low <- c()
high <- c()

for (i in 1:3) {
  tyre_laps <- laps %>% filter(compound == tyres[i])
  number_of_laps[i] <- nrow(tyre_laps)

  # Model 1 uses tyre age alone
  model_1 <- lm(gap ~ tyre_age, data = tyre_laps)
  age_alone[i] <- coef(model_1)["tyre_age"]

  # Model 2 adds lap number, which stands for the fuel burned
  model_2 <- lm(gap ~ tyre_age + lap_number, data = tyre_laps)
  start[i] <- coef(model_2)["(Intercept)"]
  wear[i] <- coef(model_2)["tyre_age"]
  fuel[i] <- coef(model_2)["lap_number"]

  # Resample whole races to get a 95% range
  resampled_wear <- c()
  for (j in 1:300) {
    picked <- data.frame(location = sample(tracks, replace = TRUE))
    picked_laps <- inner_join(picked, tyre_laps, by = "location",
                              relationship = "many-to-many")
    picked_model <- lm(gap ~ tyre_age + lap_number, data = picked_laps)
    resampled_wear[j] <- coef(picked_model)["tyre_age"]
  }
  low[i] <- quantile(resampled_wear, 0.025)
  high[i] <- quantile(resampled_wear, 0.975)
}

wear_by_tyre <- data.frame(compound = tyres,
                           number_of_laps = number_of_laps,
                           age_alone = round(age_alone, 4),
                           wear = round(wear, 4),
                           low = round(low, 4),
                           high = round(high, 4),
                           fuel = round(fuel, 4),
                           start = round(start, 4))
print(wear_by_tyre)


# ---- Wear for each track ----

number_of_laps <- c()
average_age <- c()
age_alone <- c()
wear <- c()
fuel <- c()
low <- c()
high <- c()

for (i in 1:length(tracks)) {
  track_laps <- laps %>% filter(location == tracks[i])
  number_of_laps[i] <- nrow(track_laps)
  average_age[i] <- mean(track_laps$tyre_age)

  model_1 <- lm(gap ~ tyre_age, data = track_laps)
  age_alone[i] <- coef(model_1)["tyre_age"]

  model_2 <- lm(gap ~ tyre_age + lap_number, data = track_laps)
  wear[i] <- coef(model_2)["tyre_age"]
  fuel[i] <- coef(model_2)["lap_number"]

  # Resample drivers to get a 95% range
  drivers <- unique(track_laps$driver)
  resampled_wear <- c()
  for (j in 1:300) {
    picked <- data.frame(driver = sample(drivers, replace = TRUE))
    picked_laps <- inner_join(picked, track_laps, by = "driver",
                              relationship = "many-to-many")
    picked_model <- lm(gap ~ tyre_age + lap_number, data = picked_laps)
    resampled_wear[j] <- coef(picked_model)["tyre_age"]
  }
  low[i] <- quantile(resampled_wear, 0.025)
  high[i] <- quantile(resampled_wear, 0.975)
}

wear_by_track <- data.frame(location = tracks,
                            number_of_laps = number_of_laps,
                            average_age = round(average_age, 1),
                            age_alone = round(age_alone, 4),
                            wear = round(wear, 4),
                            low = round(low, 4),
                            high = round(high, 4),
                            fuel = round(fuel, 4))
wear_by_track <- wear_by_track %>% arrange(-wear)
print(wear_by_track)

# Average the tracks, so each race counts once
print(t.test(wear_by_track$wear))

# Check if teams use tyres for less time at tracks with more wear
print(cor.test(wear_by_track$wear, wear_by_track$average_age))

# Check if each tyre was used at easy tracks or hard tracks
tracks_per_tyre <- laps %>%
  inner_join(wear_by_track, by = "location") %>%
  group_by(compound) %>%
  summarize(average_track_wear = mean(wear))
print(tracks_per_tyre)


# ---- Second check: compare cars on the same lap of the same race ----

same_lap <- laps %>%
  group_by(location, lap_number) %>%
  mutate(age_difference = tyre_age - mean(tyre_age)) %>%
  mutate(gap_difference = gap - mean(gap))

model_3 <- lm(gap_difference ~ age_difference, data = same_lap)
print(coef(model_3)["age_difference"])


# ---- Save the tables ----

write.csv(laps, "data/model_laps.csv", row.names = FALSE)
write.csv(wear_by_tyre, "results/wear_by_tyre.csv", row.names = FALSE)
write.csv(wear_by_track, "results/wear_by_track.csv", row.names = FALSE)
