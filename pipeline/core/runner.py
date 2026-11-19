import argparse
import time
import yaml
import logging
import json
from logging.handlers import RotatingFileHandler
from pathlib import Path
from theodore.app.EDA.pipeline.core.base import BaseStage, PipelineContext
from theodore.app.EDA.pipeline.stages.ingester import Ingester
from theodore.app.EDA.pipeline.stages.profiler import Profiler

STAGES_REGISTRY: dict[str, type[BaseStage]] = {
    "ingest": Ingester,
    "profile": Profiler
}

DATA_PATH = Path(__file__).parents[1] / "data"
DATA_PATH.mkdir(exist_ok=True)
LOGS_PATH = DATA_PATH / "logs"
LOGS_PATH.mkdir(exist_ok=True)
MAX_BYTES = 2 * (1024**1024) # 2mb
BACKUP_COUNT = 3

class PipelineRunner:
    def __init__(self, config_path):
        self.config_path = config_path
        self.config = self._load_config()
        self.logger = logging.getLogger(self.__class__.__name__)
        self._setup_logger()

    def _load_config(self) -> dict:
        p = Path(self.config_path).expanduser().resolve()
        if not p.exists():
            raise FileNotFoundError(f"Configuration file not found: {self.config_path}")

        with open(p, "r", encoding="utf-8") as f:
            return yaml.safe_load(f)

    def _setup_logger(self) -> None:
        format = "%(asctime)s [%(levelname)s] %(name)s: %(message)s"
        filepath = LOGS_PATH / 'pipeline_logs.log'
        file_handler = RotatingFileHandler(filename=filepath.as_posix(), backupCount=BACKUP_COUNT, maxBytes=MAX_BYTES, encoding="utf-8")
        logging.basicConfig(
            format=format,
            datefmt="%Y-%m-%d %H:%M:%S",
            handlers=[file_handler],
            level=logging.DEBUG
        )

    def run(self) -> PipelineContext:
        self.logger.info("Initializing Pipeline execution %s", self.config.get("pipeline_name", "Unnamed"))
        context = PipelineContext(
            config = self.config,
            artifacts = {},
            metrics = {},
            metadata = {},
            df_metadata = {}
        )
        start_time = time.perf_counter()
        stages_to_run = context.config.get('stages_to_run', [])
        for stage in stages_to_run:
            if stage not in STAGES_REGISTRY:
                raise ValueError(f"Unknown stage registered in config {stage}: update the stages registry or check your yaml config.")

            stage_class = STAGES_REGISTRY[stage]
            stage_instance = stage_class(config=context.config)
            self.logger.info("Handing off context to stage: %s", stage)
            context = stage_instance.execute(context)
        duration = time.perf_counter() - start_time
        self.logger.info("Pipeline Completed in %ss", f"{duration:.2f}")
        return context


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="this is a test run for the automation pipeline", add_help=True)
    parser.add_argument("--config", type=str, required=True, help="Path to the YAML configuration file.")
    args = parser.parse_args()

    runner = PipelineRunner(config_path=args.config)
    context = runner.run()
    print("********************************************************")
    print("\t\tHurrah")
    print("********************************************************")
    # print(json.dumps(context.df_metadata, indent=4, allow_nan=True, skipkeys=True))
    print(json.dumps(context.metrics, indent=4))
