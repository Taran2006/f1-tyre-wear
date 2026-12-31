# Loads the CSV files into a SQLite database, then joins and cleans the laps with SQL.

import sqlite3

import pandas as pd

RAW_FOLDER = "data/raw/"
SQL_FOLDER = "code/sql/"
TABLES = ["laps", "stints", "pit", "drivers"]


def read_query(file_name: str) -> str:
    """Return the SQL text in one file of the SQL folder."""
    with open(SQL_FOLDER + file_name) as file:
        return file.read()


connection = sqlite3.connect("data/f1.db")

# Load the list of races
sessions = pd.read_csv(RAW_FOLDER + "sessions.csv")
sessions.to_sql("sessions", connection, if_exists="replace", index=False)
races = sessions[sessions["is_cancelled"] == False]

# Load the other tables one race at a time
for table_name in TABLES:
    mode = "replace"
    for session_key in races["session_key"]:
        table = pd.read_csv(f"{RAW_FOLDER}{table_name}_{session_key}.csv")
        table.to_sql(table_name, connection, if_exists=mode, index=False)
        mode = "append"

# Find the drivers whose tyre record misses a pit stop
missed_stops = pd.read_sql(read_query("missed_stops.sql"), connection)
missed_stops.to_sql("missed_stops", connection, if_exists="replace", index=False)
print("Drivers with a wrong tyre record:", len(missed_stops))

# Count the rows after each join
for query in read_query("check_joins.sql").split(";"):
    if "SELECT" in query:
        count = pd.read_sql(query, connection)
        print(count.to_string(index=False, header=False))

# Join each lap to its tyre
lap_tyres = pd.read_sql(read_query("join_laps.sql"), connection)
lap_tyres.to_sql("lap_tyres", connection, if_exists="replace", index=False)
print("Laps after all the joins:", len(lap_tyres))

# Label the laps to remove and count them
connection.executescript(read_query("label_laps.sql"))
labels = pd.read_sql(read_query("count_labels.sql"), connection)
labels.to_csv("results/laps_removed.csv", index=False)
print(labels)

# Save the clean laps for R
clean_laps = pd.read_sql(read_query("clean_laps.sql"), connection)
clean_laps.to_csv("data/clean_laps.csv", index=False)
print("Clean laps:", len(clean_laps))

connection.close()
