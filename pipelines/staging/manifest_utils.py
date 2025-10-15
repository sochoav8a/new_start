import json
import re
from collections import defaultdict
from pathlib import Path
from typing import Dict, Iterable, List, Tuple


SLUG_REGEX = re.compile(r"[^a-z0-9_]+")


def slugify(name: str) -> str:
    """
    Convert descriptive names like 'Estandar / CxC_general' into a safe table suffix.
    """
    slug = name.lower()
    slug = slug.replace("estandar", "").replace("/", " ").replace("-", "_")
    slug = slug.replace("__", " ")
    slug = "_".join(part for part in slug.split() if part)
    slug = SLUG_REGEX.sub("_", slug)
    slug = slug.strip("_")
    return slug or "unknown"


def extract_rows(payload: Dict) -> List[Dict]:
    """
    Given a parsed JSON payload, return the list of rows inside `detalle`.
    """
    detail = payload.get("detalle")
    if isinstance(detail, dict):
        if isinstance(detail.get("Table"), list):
            return detail["Table"]
        if isinstance(detail.get("Datos"), list):
            return detail["Datos"]
    if isinstance(detail, list):
        return detail
    return []


def load_manifest_tables(manifest_path: Path) -> Dict[str, List[Dict]]:
    """
    Read a manifest and return {table_slug: [rows]} ready to persist.
    Only includes entries with status 200 and no error.
    """
    manifest_path = Path(manifest_path)
    if not manifest_path.exists():
        raise FileNotFoundError(f"Manifest not found: {manifest_path}")

    base_dir = manifest_path.parent
    manifest = json.loads(manifest_path.read_text())

    tables: Dict[str, List[Dict]] = defaultdict(list)

    for entry in manifest:
        if entry.get("error") or entry.get("status") != 200:
            continue

        output_file = entry.get("output_file")
        if not output_file:
            continue

        file_path = base_dir / output_file
        if not file_path.exists():
            continue

        payload = json.loads(file_path.read_text())
        rows = extract_rows(payload)
        if not rows:
            continue

        table_slug = slugify(entry.get("name", file_path.stem))
        tables[table_slug].extend(rows)

    return tables
