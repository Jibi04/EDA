from abc import ABC, abstractmethod
from dataclasses import dataclass, asdict
from enum import StrEnum
from typing import TypedDict
import pandas as pd
import logging
import time

class StageStatus(StrEnum):
    COMPLETED = 'completed'
    STARTING = 'starting'
    FAILED = 'failed'

@dataclass
class StageMetadata:
    stage: str
    status: StageStatus
    duration: float | None = None
    reason: str | None = None

class StageModel(TypedDict):
    stage: str
    status: StageStatus
    duration: float | None 
    reason: str | None 

@dataclass
class PipelineContext:
    config: dict
    artifacts: dict
    metrics: dict
    metadata: dict[str, StageModel]
    df: pd.DataFrame | None = None
    df_metadata: dict | None = None


class BaseStage(ABC):
    def __init__(self, config: dict):
        self.config = config
        self.logger = logging.getLogger(self.__class__.__name__)

    def execute(self, context: PipelineContext) -> PipelineContext:
        """
        :param: context
        calls stage, records stage duration, catches errors that bubbles up and logs them.
        """
        start_time = time.time()
        stage_name = self.__class__.__name__
        stage_metadata = StageMetadata(stage=stage_name, status=StageStatus.STARTING)
        self.logger.info("Starting stage: %s", stage_name)
        try:
            context = self._execute(context)
            stage_metadata.status = StageStatus.COMPLETED
            
            duration = time.time() - start_time
            stage_metadata.duration = duration
            context.metadata[stage_name] = asdict(stage_metadata)
            self.logger.info("Stage Completed: %s in %ss", stage_name, f"{duration}:.2f")
            return context
        except Exception as e:
            stage_metadata.status = StageStatus.FAILED
            stage_metadata.reason = str(e)
            context.metadata[stage_name] = asdict(stage_metadata)
            self.logger.error("Stage Failed: %s | Error: %s", stage_name, str(e))
            raise

    @abstractmethod
    def _execute(self, context: PipelineContext) -> PipelineContext:
        """Required Stage Logic"""