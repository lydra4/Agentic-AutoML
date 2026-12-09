import hydra
from omegaconf import DictConfig

from utils.general_utils import setup_logging


@hydra.main(
    version_base=None,
    config_path="../config",
    config_name="config.yaml",
)
def main(cfg: DictConfig) -> None:
    setup_logging()


if __name__ == "__main__":
    main()
