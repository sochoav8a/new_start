from __future__ import annotations

import logging
import os
import subprocess
from pathlib import Path
from typing import List


logger = logging.getLogger(__name__)


def run_dbt_command(args: List[str], env_overrides: dict | None = None) -> None:
    """Execute a dbt CLI command and raise if it fails, logging full output."""

    env = os.environ.copy()
    if env_overrides:
        env.update(env_overrides)

    project_dir = Path("/opt/airflow/dbt/analytics")
    profiles_dir = Path("/opt/airflow/dbt")

    cmd = [
        "dbt",
        *args,
        f"--project-dir={project_dir}",
        f"--profiles-dir={profiles_dir}",
        "--target=dev",
    ]

    logger.info("Running dbt command: %s", " ".join(str(c) for c in cmd))

    process = subprocess.run(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        env=env,
        text=True,
        check=False,
    )

    logger.info("dbt output:\n%s", process.stdout)

    if process.returncode != 0:
        raise RuntimeError(f"dbt command failed ({process.returncode})")
