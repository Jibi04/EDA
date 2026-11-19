# Generic profiling logic
import numpy as np
from theodore.app.EDA.pipeline.core.base import BaseStage, PipelineContext
from theodore.app.EDA.pipeline.math.stats import zscore

class Profiler(BaseStage):
    def numeric_profiler(self, context: PipelineContext) -> dict:
        self.logger.info("Starting Numeric profiling")
        original_df = context.df
        if original_df is None:
            raise ValueError("Invalid dataframe, dataframe cannot be None.")
        
        df = (original_df
              .select_dtypes(
                  include=['number']
                  )
                )
        if df.empty:
            self.logger.info("DataFrame contains no numeric columns")
            return {}
        
        numeric_profile = df.describe().T
        if context.config.get('profiling', {}).get('compute_outliers_zscores', False):
            self.logger.info("Computing outlier - zscores")

            thresh = context.config.get('profiler', {}).get('compute_outliers_zscores', {}).get('zscore_threshold', 3.0)
            z_scores_df = df.apply(zscore, axis=0)
            numeric_profile['outlier_count_z'] = [
                (np.abs(z_scores_df[col]) > thresh).sum()
                for col in z_scores_df.columns
            ]

        
        if context.config.get('profiling', {}).get('compute_outiers_iqr', False):
            self.logger.info("Computing outliers - IQR")
            percentile_25 = df.percentile(0.25)
            percentile_75 = df.percentile(0.75)
            IQR = percentile_75 - percentile_25

            lower_bound = df - 1.5 * IQR
            upper_bound = df + 1.5 * IQR

            outlier_mask = (df < lower_bound) | (df > upper_bound)
            outlier_count = outlier_mask.sum(axis=0).values
            numeric_profile['outlier_count_iqr'] = outlier_count
            numeric_profile['oulier_pcg_iqr'] = np.round(numeric_profile['outlier_count_iqr'] * 100.0 / df.shape[0], 2)

        return numeric_profile.to_dict(orient='dict')

    def general_profiler(self, context: PipelineContext) -> dict:
        self.logger.info("Starting general profiling")
        df = context.df
        df_metadata = {}

        if df is None:
            raise ValueError("Invalid DataFrame, DataFrame cannot be None")
        
        row_count, col_count = df.shape
        memory_usage = df.memory_usage(deep=True, index=False)
        total_bytes = memory_usage.sum()
        per_mb = 1024**2

        size = int(total_bytes / 1024)
        memory_usage = memory_usage / 1024
        unit = "KB"
        if total_bytes > per_mb:
            size = int(total_bytes / per_mb)
            memory_usage = memory_usage / per_mb
            unit = "MB"

        nuniques = df.nunique(axis=0).to_list()
        col_dtypes = df.dtypes.to_list()

        df_metadata[f'filesize_{unit}'] = size
        df_metadata['row_count'] = row_count
        df_metadata['column_count'] = col_count
        df_metadata['text_columns'] = df.select_dtypes(exclude=['number', 'bool', 'datetime', 'category']).columns.to_list()
        df_metadata['categorical_columns'] = df.select_dtypes(include=['category']).columns.to_list()
        df_metadata['numeric_columns'] = df.select_dtypes(include=['number']).columns.to_list()
        df_metadata['boolean_columns'] = df.select_dtypes(include=['bool']).columns.to_list()
        df_metadata['datetime_columns'] = df.select_dtypes(include=['datetime']).columns.to_list()

        df_metadata['tabular_metadata'] = {
            'unique_values': nuniques,
            'datatypes': col_dtypes,
            f'col_memory_usage_{unit}': list(map(str, memory_usage))
        }
        if context.config.get('profiling', {}).get('check_missing_values', False):
            null_counts = df.isna().sum(axis=0).to_list()
            df_metadata['tabular_metadata']['null_count'] = null_counts

        return df_metadata

    def _execute(self, context: PipelineContext) -> PipelineContext:
        numeric_metrics = self.numeric_profiler(context)
        df_metadata = self.general_profiler(context)

        context.metrics.update(numeric_metrics)
        context.df_metadata.update(df_metadata)

        return context
