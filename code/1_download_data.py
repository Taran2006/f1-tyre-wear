# Downloads every 2026 Formula 1 race from OpenF1 and saves it as CSV files.

import os
import time

import pandas as pd

BASE_LINK = "https://api.openf1.org/v1/"
RAW_FOLDER = "data/raw/"
TABLES = ["laps", "stints", "pit", "drivers"]


def download_table(link: str, file_name: str) -> pd.DataFrame:
    """Save the table at link as a CSV file and return the table."""
    table = pd.read_csv(link)
    table.to_csv(RAW_FOLDER + file_name, index=False)
    # Pause to stay under 30 links a minute
    time.sleep(2)
    return table


os.makedirs(RAW_FOLDER, exist_ok=True)

# Get the list of races
sessions_link = BASE_LINK + "sessions?year=2026&session_name=Race&csv=true"
sessions = download_table(sessions_link, "sessions.csv")

# Leave out the cancelled races
races = sessions[sessions["is_cancelled"] == False]
print("Races in the list:", len(sessions))
print("Races that were run:", len(races))

# Download four tables for each race and count the rows
row_counts = {"laps": 0, "stints": 0, "pit": 0, "drivers": 0}

for session_key in races["session_key"]:
    for table_name in TABLES:
        link = f"{BASE_LINK}{table_name}?session_key={session_key}&csv=true"
        table = download_table(link, f"{table_name}_{session_key}.csv")
        row_counts[table_name] = row_counts[table_name] + len(table)
    print("Saved race", session_key)

print("Rows downloaded:", row_counts)
