from omegaconf import DictConfig, OmegaConf

from src.prepare_data import main


def make_cfg() -> DictConfig:
    return OmegaConf.create(
        {
            "paths": {
                "raw_dir": "data/01-raw",
                "preprocessed_dir": "data/02-preprocessed",
            },
            "split": {"seed": 42, "test_size": 0.2},
            "datasets": {},
        }
    )


def test_main_runs_with_in_memory_config() -> None:
    assert main(make_cfg()) is None
