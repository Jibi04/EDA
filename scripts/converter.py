import pandas as pd
import sqlite3
from pathlib import Path

data_dir = Path(__file__).parents[1]/"data/"
stata_data_dir = data_dir / "datasets/stata/nigeria_agriculture"


def converter(filepath: str, table_name: str, db_path: str):
    connection = sqlite3.connect(db_path)
    df = pd.read_stata(
        filepath_or_buffer=filepath,
        convert_categoricals=False,
    )
    df.to_sql(
        name=table_name,
        con=connection,
        if_exists="fail",
        index=False
    )

if __name__ == "__main__":
    db_path = data_dir / "nigeria_agriculture.db"
    paths = [
        "1_households.dta",
        # "10_Plots_drySeason.dta",
        # "11_Crops_drySeason.dta",
        # "12_Harvest_drySeason.dta",
        # "13_Seed_use_drySeason.dta",
        # "14_Input_use_drySeason.dta"
        ]
    for p in paths:
        fullpath = stata_data_dir / p
        # table_name = p[3:-4].lower()
        table_name = "households"
        converter(
            filepath=str(fullpath),
            table_name=table_name,
            db_path=str(db_path)
        )
        print(f"'{table_name}' created.")
