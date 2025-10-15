#!/usr/bin/env python3
from __future__ import annotations

import json
import re
from pathlib import Path

RUN_DIR = Path('storage/raw')
DBT_STAGING_DIR = Path('infra/dbt/analytics/models/staging')
SCHEMA_FILE = DBT_STAGING_DIR / 'schema.yml'


def slugify(name: str) -> str:
    slug = name.lower()
    slug = slug.replace('estandar', '')
    slug = slug.replace('/', ' ')
    slug = slug.replace('-', ' ')
    slug = slug.replace('__', ' ')
    slug = re.sub(r"[^a-z0-9_\s]", " ", slug)
    slug = re.sub(r"\s+", "_", slug)
    slug = re.sub(r"_+", "_", slug)
    slug = slug.strip('_')
    return slug or 'unknown'


def find_latest_manifest() -> Path:
    runs = sorted(RUN_DIR.glob('run=*'))
    for run in reversed(runs):
        manifest = run / '_manifest.json'
        if manifest.exists():
            return manifest
    raise FileNotFoundError('No manifest found under storage/raw')


def load_rows(file_path: Path) -> list[dict]:
    data = json.loads(file_path.read_text())
    detail = data.get('detalle', {})
    rows = []
    if isinstance(detail, dict):
        if isinstance(detail.get('Table'), list):
            rows = detail['Table']
        elif isinstance(detail.get('Datos'), list):
            rows = detail['Datos']
    elif isinstance(detail, list):
        rows = detail
    return rows or []


def ensure_schema_header() -> list[str]:
    if not SCHEMA_FILE.exists():
        SCHEMA_FILE.write_text('version: 2\n\nmodels:\n')
    lines = SCHEMA_FILE.read_text().splitlines()
    if not lines:
        lines = ['version: 2', '', 'models:']
    return lines


def append_schema_entry(lines: list[str], model_name: str, human_name: str) -> list[str]:
    entry = [
        f"  - name: {model_name}",
        f"    description: \"Auto-generated staging model for {human_name}.\"",
    ]
    if lines and lines[-1].strip():
        lines.append('')
    lines.extend(entry)
    return lines


def create_model(model_name: str, slug: str, rows: list[dict]) -> None:
    if not rows:
        return
    columns = sorted(rows[0].keys())
    file_path = DBT_STAGING_DIR / f"{model_name}.sql"
    record_columns = ',\n         '.join(f"{col} text" for col in columns)
    select_columns = ',\n    '.join(f"record.{col} as {col}" for col in columns)
    sql = f"""with source as (\n    select run_id, payload\n    from stg.raw_{slug}\n)\n\nselect\n    run_id,\n    {select_columns}\nfrom source,\n     lateral jsonb_to_record(payload) as record(\n         {record_columns}\n     )\n"""
    file_path.write_text(sql)


def main() -> None:
    manifest_path = find_latest_manifest()
    manifest = json.loads(manifest_path.read_text())
    base_dir = manifest_path.parent

    schema_lines = ensure_schema_header()

    existing_models = {p.stem for p in DBT_STAGING_DIR.glob('stg_*.sql')}
    existing_schema_models = {line.strip().split(':')[1].strip() for line in schema_lines if line.strip().startswith('- name:')}

    created = []

    for entry in manifest:
        if entry.get('error') or entry.get('status') != 200:
            continue
        raw_name = entry.get('name', 'unknown')
        slug = slugify(raw_name)
        model_name = f"stg_{slug}"
        if model_name in existing_models:
            continue
        output_file = entry.get('output_file')
        if not output_file:
            continue
        file_path = base_dir / output_file
        if not file_path.exists():
            continue
        rows = load_rows(file_path)
        if not rows:
            continue
        create_model(model_name, slug, rows)
        created.append((model_name, raw_name))
        existing_models.add(model_name)
        if model_name not in existing_schema_models:
            schema_lines = append_schema_entry(schema_lines, model_name, raw_name)
            existing_schema_models.add(model_name)

    if created:
        SCHEMA_FILE.write_text('\n'.join(schema_lines) + '\n')
        print(f"Created {len(created)} staging models:")
        for model_name, raw_name in created:
            print(f" - {model_name} ({raw_name})")
    else:
        print("No new models generated")


if __name__ == "__main__":
    main()
