# Downloads the speed of the top two finishers in Montréal on their fastest laps.

import time

import pandas as pd

BASE_LINK = "https://api.openf1.org/v1/"
MONTREAL = 11291


def to_seconds(date: str) -> float:
    """Return the clock time in a date as seconds since midnight."""
    clock = date[11:].split("+")[0]
    hours, minutes, seconds = clock.split(":")
    return int(hours) * 3600 + int(minutes) * 60 + float(seconds)


def to_clock(total_seconds: float) -> str:
    """Return seconds since midnight as a clock time, such as 21:36:49.832."""
    hours = int(total_seconds // 3600)
    minutes = int(total_seconds % 3600 // 60)
    seconds = total_seconds % 60
    return f"{hours:02d}:{minutes:02d}:{seconds:06.3f}"


# Find the top two finishers
result_link = f"{BASE_LINK}session_result?session_key={MONTREAL}&position%3C=2&csv=true"
result = pd.read_csv(result_link).sort_values("position")
time.sleep(2)

laps = pd.read_csv(f"data/raw/laps_{MONTREAL}.csv")
drivers = pd.read_csv(f"data/raw/drivers_{MONTREAL}.csv")

for number in result["driver_number"]:
    # Find the driver's name and fastest lap
    driver = drivers[drivers["driver_number"] == number]
    name = driver["last_name"].values[0]
    driver_laps = laps[laps["driver_number"] == number].sort_values("lap_duration")
    lap_number = driver_laps["lap_number"].values[0]
    lap_time = driver_laps["lap_duration"].values[0]
    lap_date = driver_laps["date_start"].values[0]
    print(name, "- fastest lap:", lap_number, "- lap time:", lap_time)

    # Work out when the lap started and ended
    lap_start = to_seconds(lap_date)
    day = lap_date[:10]
    first_date = f"{day}T{to_clock(lap_start)}"
    last_date = f"{day}T{to_clock(lap_start + lap_time)}"

    # Download the speed during that lap
    link = f"{BASE_LINK}car_data?session_key={MONTREAL}&driver_number={number}"
    link = f"{link}&date%3E={first_date}&date%3C={last_date}&csv=true"
    speed = pd.read_csv(link)
    time.sleep(2)

    # Add up speed x time to get the distance around the lap
    distances = []
    distance = 0
    time_before = 0
    for i in range(len(speed)):
        time_now = to_seconds(speed["date"][i]) - lap_start
        distance = distance + speed["speed"][i] / 3.6 * (time_now - time_before)
        distances.append(round(distance))
        time_before = time_now

    speed["driver"] = name
    speed["distance"] = distances
    speed.to_csv(f"data/montreal_speed_{name}.csv", index=False)
    print("Speed readings:", len(speed), "- lap length in metres:", round(distance))
