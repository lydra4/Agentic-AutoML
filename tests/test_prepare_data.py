from collections.abc import Iterator
from pathlib import Path

import pytest
from hydra import compose, initialize_config_dir
from hydra.core.global_hydra import GlobalHydra
from omegaconf import DictConfig

from src.prepare_data import main

CONFIG_DIR = Path(__file__).resolve().parents[1] / "config"
REQUIRED_DATASET_KEYS = {"loader", "target", "task_type", "metric", "drop_columns"}


@pytest.fixture
def cfg() -> Iterator[DictConfig]:
    GlobalHydra.instance().clear()
    with initialize_config_dir(version_base=None, config_dir=str(CONFIG_DIR)):
        yield compose(config_name="config")
    GlobalHydra.instance().clear()


def test_config_composes_with_datasets(cfg: DictConfig) -> None:
    assert len(cfg.datasets) > 0


def test_every_dataset_has_required_keys(cfg: DictConfig) -> None:
    for name, dataset in cfg.datasets.items():
        missing = REQUIRED_DATASET_KEYS - set(dataset)
        assert not missing, f"dataset '{name}' is missing keys: {sorted(missing)}"


def test_main_runs_with_composed_config(cfg: DictConfig) -> None:
    assert main(cfg) is None
