"""
Data loading and schema validation
"""

import pandas as pd
import numpy as np
from theodore.app.EDA.pipeline.core.base import BaseStage, PipelineContext
from theodore.app.EDA.pipeline.utils.file_operations import resolve_path

EXTENSION_MAP = {
    ".csv": pd.read_csv,
    ".dta": pd.read_stata
}

class Ingester(BaseStage):
    def _execute(self, context: PipelineContext) -> PipelineContext:
        """
        param: context
        validates dataset is not empty and ensures target variable exists if regression analysis is required.
        """
        input_path = self.config["io"]["input_path"]
        self.logger.info("loading raw dataset from %s", input_path)
        df_path = resolve_path(input_path)

        if df_path is None:
            raise FileNotFoundError(f"file {input_path} does not exist")

        path_extension = df_path.suffix.lower()
        if path_extension not in EXTENSION_MAP:
            raise ValueError("unrecognized data path {input_path}")

        other_params = self.config.get("other_params", {}) or {}
        df: pd.DataFrame = EXTENSION_MAP[path_extension](df_path.as_posix(), **other_params)

        if df.empty:
            raise ValueError(f"File {input_path} is empty")

        if "analytics" in context.config["stages_to_run"]:
            analytics = context.config["analytics"]
            if "regression" in analytics:
                target_column_name = analytics.get("target_column", None)
                if target_column_name is None:
                    raise ValueError("Cannot perform analytics without a target_column")

                if target_column_name not in df.columns.values:
                    raise KeyError(f"Invalid target_column name '{target_column_name}'")

                validation_df = df.copy()

                validation_df['numeric_target'] = validation_df[target_column_name].to_numeric(errors="coerce")
                if validation_df['numeric_target'].isna().all():
                    raise ValueError(f"Target Variable cannot be non-numeric '{target_column_name}'")

                validation_df.drop("numeric_target", axis=1, inplace=True)
        context.df = df

        self.logger.info("Successfully loaded dataset with shape %s", df.shape)
        return context