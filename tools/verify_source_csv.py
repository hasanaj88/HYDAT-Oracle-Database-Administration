"""Read only; accepts the original three source CSVs in a user-provided folder."""
import argparse
import calendar
import csv
import json
from pathlib import Path

def verify(directory):
    def rows(name):
        with (directory / name).open(encoding="utf-8-sig", newline="") as f:
            yield from csv.DictReader(f)
    stations = list(rows("03a_ON_STATIONS.csv"))
    symbols = list(rows("03b_DATA_SYMBOLS.csv"))
    station_ids = {r["STATION_NUMBER"] for r in stations}
    symbol_ids = {r["SYMBOL_ID"] for r in symbols}
    keys, years = set(), set()
    total = duplicate = orphan = daily = invalid_days = unknown_symbols = 0
    for record in rows("03c_ON_DLY_FLOWS.csv"):
        total += 1
        key = (record["STATION_NUMBER"], int(record["YEAR"]), int(record["MONTH"]))
        duplicate += key in keys
        keys.add(key)
        orphan += key[0] not in station_ids
        years.add(key[1])
        days = calendar.monthrange(key[1], key[2])[1]
        for day in range(1, 32):
            value = record[f"FLOW{day}"].strip()
            symbol = record[f"FLOW_SYMBOL{day}"].strip()
            daily += bool(value) and day <= days
            invalid_days += bool(value) and day > days
            unknown_symbols += bool(value and symbol and symbol not in symbol_ids) and day <= days
    return dict(stations=len(stations), distinct_stations=len(station_ids),
                symbols=len(symbols), distinct_symbols=len(symbol_ids), monthly_rows=total,
                duplicate_monthly_keys=duplicate, orphan_station_rows=orphan,
                derived_daily_nonempty=daily, nonempty_invalid_days=invalid_days,
                unrecognized_nonempty_symbols=unknown_symbols, year_min=min(years), year_max=max(years))

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    print(json.dumps(verify(args.directory), indent=2))
