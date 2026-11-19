"""
Data loading and schema validation
"""

import pandas as pd
from theodore.app.EDA.pipeline.core.base import BaseStage, PipelineContext
from theodore.app.EDA.pipeline.utils.file_operations import resolve_path

EXTENSION_MAP = {
    ".csv": pd.read_csv,
    ".dta": pd.read_stata
}

class Ingester(BaseStage):
    def _execute(self, context: PipelineContext) -> PipelineContext:
        input_path = self.config["io"]["input_path"]
        self.logger.info("loading raw dataset from %s", input_path)
        df_path = resolve_path(input_path)

        if df_path is None:
            raise FileNotFoundError("file %s does not exist", input_path)

        if df_path.suffix not in EXTENSION_MAP:
            raise ValueError("unrecognized data path %s", input_path)

        other_params = self.config.get("other_params", {})
        df = EXTENSION_MAP[df_path.suffix](df_path.as_posix(), **other_params)

        context.df = df

        self.logger.info("Successfully loaded dataset with shape %s", df.shape)
        return context