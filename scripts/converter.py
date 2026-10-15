import os
import json
from typing import Any
import pandas as pd
import sqlite3
from pathlib import Path

data_dir = Path(__file__).parents[1]/"data/"
db_path = data_dir / "nigeria_agriculture.db"
stata_data_dir = data_dir / "datasets/stata/nigeria_agriculture"


def convert_file_to_sql(filepath: str, table_name: str, db_path: str, fmt: str = ".dta", convert_categoricals: bool = True) -> None:
    connection = sqlite3.connect(db_path)
    df: pd.DataFrame | None = None
    match fmt:
        case ".dta":
            df = pd.read_stata(
                filepath_or_buffer=filepath,
                convert_categoricals=convert_categoricals
            )
        case ".csv":
            df = pd.read_csv(
                filepath_or_buffer=filepath,
            )

    if df is None:
        raise ValueError(
            f"Invalid data format: {fmt}"
        )
    
    df.to_sql(
        name=table_name,
        con=connection,
        if_exists="replace",
        index=False
    )

def stringify_keys(data):
    if isinstance(data, dict):
        return {
            str(key): stringify_keys(val)
            for key, val in data.items()
        }
    if isinstance(data, list):
        return [stringify_keys(item) for item in data]
    return data

def del_all_(fmt: str, target_dir: Path):
    if not target_dir.exists():
        raise ValueError(
            f"target dir {target_dir} non existent"
        )
    
    for p in target_dir.iterdir():
        if p.is_dir():
            for path in p.iterdir():
                if path.is_dir():
                    continue
                if path.suffix == fmt:
                    path.unlink(missing_ok=True)
                    print(path.name, " deleted.")
    return

def get_values_labels(filepath: str, store_path: str, table_name):

    with pd.io.stata.StataReader(filepath) as reader:
        data1 = json.dumps(
            stringify_keys(reader.value_labels()),
            indent=6
        )
        data2 = json.dumps(
            stringify_keys(reader.variable_labels()),
            indent=6
            )
        print(print("value  labels"))
        with open(store_path, 'a') as f:
            f.write(table_name)
            f.write("Value Labels")
            f.write(data1)
            f.write("variables labels")
            f.write(data2)

def rename_columns(stata_path: Path, rename_dict, convert_categoricals: bool = True) -> Path:
    df = pd.read_stata(
        stata_path,
        convert_categoricals=convert_categoricals
    )
    new_path_name = stata_path.with_name(stata_path.stem.lower() + "_col_renamed.csv")
    df = df.rename(
        columns=rename_dict
    )
    df.to_csv(new_path_name, index=False)

    return new_path_name

def convert_caller():
    paths = [
            # "1_households.dta",
            "10_Plots_drySeason.dta",
            "11_Crops_drySeason.dta",
            "12_Harvest_drySeason.dta",
            "13_Seed_use_drySeason.dta",
            "14_Input_use_drySeason.dta",
            "7_Harvested_PermCrops.dta",
            "6_Permanent_Crops.dta",
            "2_hh_member.dta"
            ]
    for p in paths:
        fullpath = stata_data_dir / p
        table_name = "_".join(
            Path(p).stem.split("_")[1:]
        ).lower()
        convert_file_to_sql(
            filepath=str(fullpath),
            table_name=table_name,
            db_path=str(db_path),
            fmt="stata"
        )
        print(f"'{table_name}' created.")

        print(table_name.upper())
        get_values_labels(filepath=str(fullpath), store_path=f"{fullpath.with_name(table_name + '.json')}", table_name=table_name)
        print(f"{table_name} done.")

def rename_caller(target_dir: Path = stata_data_dir):
    all_paths = []
    for p in target_dir.iterdir():
        if p.is_dir():
            dir_paths = []
            for path in p.iterdir():
                if path.is_dir():
                    continue
                if path.suffix == ".dta":
                    dir_paths.append(path)
                if path.name == "rename.json":
                    dir_paths.append(path)
            all_paths.append(dir_paths)

    for p in all_paths:
        if len(p) != 2:
            continue
        stata, rename_file = p
        try:
            rename_dict_str = rename_file.read_text()
            rename_dict = json.loads(rename_dict_str)
            new_col_name = rename_columns(stata_path=stata, rename_dict=rename_dict)
            print(f"new csv file name: {new_col_name}")
        except json.JSONDecodeError:
            print(f"error: empty json file {stata.name}")
            continue
        except ValueError as e:
            print(f"Convert Error:  {str(e)}. skipping {stata.name}")
            continue

def get_matches(fmt:str, dir_to_search: Path | str) -> list[Path]:
    """fmt is the file extension to search for."""
    matches = []
    dir_as_path = Path(dir_to_search).expanduser().resolve()

    if not dir_as_path.exists():
        raise FileNotFoundError(
            f"Invalid dir to search {dir_to_search}"
        )
    for p in dir_as_path.iterdir():
        if p.is_dir():
            for path in p.iterdir():
                if path.suffix == fmt.lower():
                    matches.append(path)
    return matches

def sql_converter(
    extension: str, 
    dir_to_search: str | Path, 
    convert_categoricals: bool = True
) -> None:
    if extension not in (".dta", ".csv"):
        raise ValueError(
            f"invalid file format: {extension}"
        )
    
    matches = get_matches(fmt=extension, dir_to_search = dir_to_search)
    for p in matches:
        table_name = p.stem
        try:
            convert_file_to_sql(
                filepath=str(p), 
                table_name=table_name, 
                db_path=str(db_path), 
                fmt=extension, 
                convert_categoricals=convert_categoricals
            )
            print(f"{p.name} converted, table_name: {table_name}")
        except ValueError as e:
            print(f"Error at {p.name} skipping...")
            continue

if __name__ == "__main__":
    del_all_(fmt=".csv", target_dir=stata_data_dir)
    rename_caller()
    households_path = stata_data_dir / "households/1_households.dta"
    rename_path = stata_data_dir / "households/rename.json"
    rename_dict = json.loads(rename_path.read_text())

    rename_columns(stata_path=households_path, rename_dict=rename_dict, convert_categoricals=False)
    print("households renamed.")

    sql_converter(
        extension=".csv",
        dir_to_search=stata_data_dir,
    )