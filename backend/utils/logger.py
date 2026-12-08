"""
Centralized logging setup for CrimeVision AI backend.
"""
import logging
from logging.handlers import RotatingFileHandler
from config import LOG_DIR


def setup_logger(name: str, level: int = logging.INFO) -> logging.Logger:
    """Create or retrieve a configured logger with console and rotating file handlers."""
    logger = logging.getLogger(name)
    if logger.handlers:
        return logger

    logger.setLevel(level)
    formatter = logging.Formatter(
        "%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )

    console_handler = logging.StreamHandler()
    console_handler.setFormatter(formatter)
    logger.addHandler(console_handler)

    log_file = LOG_DIR / "crimevision.log"
    file_handler = RotatingFileHandler(log_file, maxBytes=5 * 1024 * 1024, backupCount=3, encoding="utf-8")
    file_handler.setFormatter(formatter)
    logger.addHandler(file_handler)

    logger.propagate = False
    return logger


app_logger = setup_logger("crimevision_app")
