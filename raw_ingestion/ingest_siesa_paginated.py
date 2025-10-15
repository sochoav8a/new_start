"""
Ingestor de Siesa con soporte completo de paginación.
Itera sobre todas las páginas disponibles de cada endpoint.
"""
import argparse
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
from typing import Dict, Iterable, List, Tuple, Union


DEFAULT_TIMEOUT = 120
REQUIRED_HEADERS = ("ConniKey", "ConniToken")
VAR_OPEN = "{{"
VAR_CLOSE = "}}"
ALLOWED_HOST = "servicios.siesacloud.com"
DISALLOWED_HOSTS = {"serviciosqa.siesacloud.com"}


def load_env(env_path: Path) -> Dict[str, str]:
    data: Dict[str, str] = {}
    if env_path.exists():
        for line in env_path.read_text().splitlines():
            stripped = line.strip()
            if not stripped or stripped.startswith("#") or "=" not in stripped:
                continue
            key, value = stripped.split("=", 1)
            data[key.strip()] = value.strip()
    return data


def resolve_variables(text: str, env: Dict[str, str]) -> str:
    if not isinstance(text, str):
        return text
    resolved = text
    while VAR_OPEN in resolved and VAR_CLOSE in resolved:
        start = resolved.find(VAR_OPEN)
        end = resolved.find(VAR_CLOSE, start)
        if end == -1:
            break
        key = resolved[start + len(VAR_OPEN) : end]
        value = env.get(key, resolved[start : end + len(VAR_CLOSE)])
        resolved = resolved[:start] + value + resolved[end + len(VAR_CLOSE) :]
    return resolved


def update_pagination_param(url: str, page_num: int, page_size: int = 100) -> str:
    """
    Actualiza el parámetro de paginación en la URL.
    Formato Siesa: paginacion=numPag=1|tamPag=100
    """
    parts = urllib.parse.urlsplit(url)
    query_dict = dict(urllib.parse.parse_qsl(parts.query))

    # Actualizar el parámetro de paginación
    query_dict['paginacion'] = f'numPag={page_num}|tamPag={page_size}'

    new_query = urllib.parse.urlencode(query_dict)
    return urllib.parse.urlunsplit((parts.scheme, parts.netloc, parts.path, new_query, parts.fragment))


def build_url(url_data: Dict, env: Dict[str, str]) -> str:
    raw = resolve_variables(url_data.get("raw") or "", env).strip()
    if raw:
        parts = urllib.parse.urlsplit(raw)
        path = urllib.parse.quote(parts.path or "", safe="/")
        query_pairs = urllib.parse.parse_qsl(parts.query, keep_blank_values=True)
        query = urllib.parse.urlencode(query_pairs, doseq=True)
        return urllib.parse.urlunsplit((parts.scheme, parts.netloc, path, query, parts.fragment))

    protocol = resolve_variables(url_data.get("protocol") or "https", env)
    host = url_data.get("host") or []
    host_str = ".".join(resolve_variables(part, env) for part in host if part)

    path_segments = url_data.get("path") or []
    path = "/" + "/".join(
        urllib.parse.quote(resolve_variables(segment, env).strip("/"))
        for segment in path_segments
        if segment
    )

    query_items: List[Tuple[str, str]] = []
    for item in url_data.get("query") or []:
        key = resolve_variables(item.get("key") or "", env)
        value = resolve_variables(item.get("value") or "", env)
        if key:
            query_items.append((key, value))

    query = urllib.parse.urlencode(query_items, doseq=True)
    return urllib.parse.urlunsplit((protocol, host_str, path, query, ""))


def build_request(url: str, headers: Dict[str, str]) -> urllib.request.Request:
    req = urllib.request.Request(url=url, method="GET")
    for header, value in headers.items():
        req.add_header(header, value)
    return req


def ensure_allowed_host(url: str, allow_conversion: bool = True) -> str:
    if not url:
        return url

    parts = urllib.parse.urlsplit(url)
    host = (parts.hostname or "").lower()

    if not host:
        return url

    if host == ALLOWED_HOST:
        return url

    if host in DISALLOWED_HOSTS:
        if allow_conversion:
            port = f":{parts.port}" if parts.port else ""
            sanitized = parts._replace(netloc=f"{ALLOWED_HOST}{port}")
            return urllib.parse.urlunsplit(sanitized)
        raise RuntimeError(
            f"Detected disallowed host '{parts.netloc}' in URL '{url}'. Only {ALLOWED_HOST} is permitted."
        )

    raise RuntimeError(
        f"Unexpected host '{parts.netloc}' in URL '{url}'. Only {ALLOWED_HOST} is permitted."
    )


def fetch(url: str, headers: Dict[str, str], timeout: float) -> Dict:
    req = build_request(url, headers)
    started = time.time()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as response:
            payload = response.read()
            elapsed = time.time() - started
            return {
                "status": response.status,
                "elapsed": elapsed,
                "body": payload,
                "error": None,
            }
    except urllib.error.HTTPError as err:
        payload = err.read() if err.fp else b""
        elapsed = time.time() - started
        return {
            "status": err.code,
            "elapsed": elapsed,
            "body": payload,
            "error": f"{err.code} {err.reason}",
        }
    except Exception as exc:
        elapsed = time.time() - started
        return {
            "status": None,
            "elapsed": elapsed,
            "body": b"",
            "error": str(exc),
        }


def extract_pagination_info(response_body: bytes) -> Dict:
    """
    Extrae información de paginación de la respuesta.
    Retorna: {total_pages, current_page, page_size, total_records}
    """
    try:
        data = json.loads(response_body)
        detalle = data.get("detalle", {})

        if isinstance(detalle, dict):
            return {
                "total_pages": detalle.get("total_páginas", detalle.get("total_paginas", 1)),
                "current_page": detalle.get("página_actual", detalle.get("pagina_actual", 1)),
                "page_size": detalle.get("tamaño_página", detalle.get("tamano_pagina", 100)),
                "total_records": detalle.get("total_registros", 0),
            }
    except:
        pass

    return {"total_pages": 1, "current_page": 1, "page_size": 100, "total_records": 0}


def fetch_all_pages(
    base_url: str,
    headers: Dict[str, str],
    timeout: float,
    name: str,
    max_pages: int = None
) -> List[Dict]:
    """
    Fetch all pages from a paginated endpoint.
    Returns list of all records combined from all pages.
    """
    all_records = []
    current_page = 1
    total_pages = None

    while True:
        # Update URL with current page number
        url = update_pagination_param(base_url, current_page)

        print(f"[FETCH] {name} - Page {current_page}{f'/{total_pages}' if total_pages else ''}")

        result = fetch(url, headers, timeout)

        if result["error"]:
            print(f"[ERROR] {name} - Page {current_page}: {result['error']}", file=sys.stderr)
            break

        # Parse response
        try:
            data = json.loads(result["body"])
            pagination_info = extract_pagination_info(result["body"])

            # Update total pages from first response
            if total_pages is None:
                total_pages = pagination_info["total_pages"]
                print(f"[INFO] {name} - Total pages: {total_pages}, Total records: {pagination_info['total_records']}")

            # Extract records
            detalle = data.get("detalle", {})
            if isinstance(detalle, dict):
                records = detalle.get("Datos", detalle.get("Table", []))
            elif isinstance(detalle, list):
                records = detalle
            else:
                records = []

            if records:
                all_records.extend(records)
                print(f"[OK] {name} - Page {current_page}: {len(records)} records (total so far: {len(all_records)})")
            else:
                print(f"[WARN] {name} - Page {current_page}: No records found")

            # Check if we should continue
            if current_page >= total_pages:
                break

            if max_pages and current_page >= max_pages:
                print(f"[LIMIT] {name} - Reached max pages limit: {max_pages}")
                break

            current_page += 1

            # Small delay to avoid rate limiting
            time.sleep(0.1)

        except Exception as e:
            print(f"[ERROR] {name} - Page {current_page}: Failed to parse response: {e}", file=sys.stderr)
            break

    return all_records


def collect_requests(collection: Dict) -> List[Dict]:
    requests: List[Dict] = []

    def walk(items: Iterable[Dict], parents: List[str]) -> None:
        for item in items:
            name = item.get("name", "")
            if "item" in item:
                walk(item["item"], parents + [name])
            elif "request" in item:
                requests.append(
                    {
                        "name": " / ".join(parents + [name]),
                        "request": item["request"],
                    }
                )

    walk(collection.get("item", []), [])
    return requests


def run_ingestion(
    collection_path: Union[Path, str],
    env_path: Union[Path, str],
    output_dir: Union[Path, str],
    timeout: float = DEFAULT_TIMEOUT,
    force_prod: bool = True,
    max_pages_per_endpoint: int = None,
) -> Dict[str, str]:
    collection_path = Path(collection_path)
    if not collection_path.exists():
        raise FileNotFoundError(f"Collection file not found: {collection_path}")

    env = load_env(Path(env_path))
    missing = [key for key in REQUIRED_HEADERS if key not in env or not env[key]]
    if missing:
        raise RuntimeError(f"Missing headers: {', '.join(missing)}")

    with collection_path.open() as handle:
        collection = json.load(handle)

    requests = collect_requests(collection)

    timestamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    output_root = Path(output_dir) / f"run={timestamp}"
    output_root.mkdir(parents=True, exist_ok=True)

    headers = {key: env[key] for key in REQUIRED_HEADERS}
    manifest = []

    for entry in requests:
        req = entry["request"]
        url_struct = req.get("url", {})
        base_url = build_url(url_struct, env)
        base_url = ensure_allowed_host(base_url, allow_conversion=force_prod)

        print(f"\n{'='*80}")
        print(f"Processing: {entry['name']}")
        print(f"{'='*80}")

        start_time = time.time()

        # Fetch all pages
        all_records = fetch_all_pages(
            base_url,
            headers,
            timeout,
            entry['name'],
            max_pages_per_endpoint
        )

        elapsed = time.time() - start_time

        # Save combined result
        combined_response = {
            "codigo": 0,
            "mensaje": "Transacción Exitosa (todas las páginas)",
            "detalle": {
                "total_registros": len(all_records),
                "páginas_procesadas": "todas",
                "Datos": all_records if all_records else []
            }
        }

        file_safe_name = entry["name"].replace(" ", "_").replace("/", "__")
        payload_path = output_root / f"{file_safe_name}.json"
        payload_path.write_text(json.dumps(combined_response, ensure_ascii=False, indent=2))

        manifest.append(
            {
                "name": entry["name"],
                "base_url": base_url,
                "status": 200 if all_records else 500,
                "elapsed": elapsed,
                "error": None if all_records else "No records fetched",
                "output_file": str(payload_path.relative_to(output_root)),
                "total_records": len(all_records),
            }
        )

        if all_records:
            print(f"[SUCCESS] {entry['name']} - Total: {len(all_records)} records in {elapsed:.2f}s")
        else:
            print(f"[FAIL] {entry['name']} - No records fetched", file=sys.stderr)

    manifest_path = output_root / "_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False))

    total_records = sum(m["total_records"] for m in manifest)
    print(f"\n{'='*80}")
    print(f"✅ Wrote {len(manifest)} endpoints with {total_records:,} total records under {output_root}")
    print(f"{'='*80}\n")

    return {
        "output_root": str(output_root),
        "manifest_path": str(manifest_path),
        "total_records": total_records,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Siesa ingestion with full pagination support")
    parser.add_argument(
        "--collection",
        default="ConsultasEstandarTecnotienda.postman_collection.json",
        help="Postman collection file path",
    )
    parser.add_argument(
        "--env-file",
        default=".env",
        help="Env file containing ConniKey and ConniToken",
    )
    parser.add_argument(
        "--output",
        default="storage/raw",
        help="Directory to store raw responses",
    )
    parser.add_argument(
        "--timeout",
        type=float,
        default=DEFAULT_TIMEOUT,
        help="Request timeout seconds",
    )
    parser.add_argument(
        "--force-prod",
        action="store_true",
        default=True,
        help="Ensure Siesa requests use the production host (always enforced).",
    )
    parser.add_argument(
        "--max-pages",
        type=int,
        default=None,
        help="Max pages per endpoint (for testing, default: unlimited)",
    )
    args = parser.parse_args()

    try:
        result = run_ingestion(
            collection_path=args.collection,
            env_path=args.env_file,
            output_dir=args.output,
            timeout=args.timeout,
            force_prod=args.force_prod,
            max_pages_per_endpoint=args.max_pages,
        )
        print(f"\n✅ Ingestion completed successfully!")
        print(f"   Total records: {result['total_records']:,}")
        print(f"   Output: {result['output_root']}")
    except Exception as exc:
        print(f"\n❌ Error: {exc}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
