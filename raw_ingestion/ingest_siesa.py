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


def build_url(url_data: Dict, env: Dict[str, str]) -> str:
    raw = resolve_variables(url_data.get("raw") or "", env).strip()
    if raw:
        parts = urllib.parse.urlsplit(raw)
        path = urllib.parse.quote(parts.path or "", safe="/")
        query_pairs = urllib.parse.parse_qsl(parts.query, keep_blank_values=True)
        cleaned_pairs = [(k, v) for k, v in query_pairs if k.lower() != "parametros"]
        query = urllib.parse.urlencode(cleaned_pairs, doseq=True)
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
        if key.lower() == "parametros":
            continue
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
        url = build_url(url_struct, env)
        url = ensure_allowed_host(url, allow_conversion=force_prod)

        result = fetch(url, headers, timeout)
        file_safe_name = entry["name"].replace(" ", "_").replace("/", "__")
        payload_path = output_root / f"{file_safe_name}.json"
        payload_path.write_bytes(result["body"])

        manifest.append(
            {
                "name": entry["name"],
                "url": url,
                "status": result["status"],
                "elapsed": result["elapsed"],
                "error": result["error"],
                "output_file": str(payload_path.relative_to(output_root)),
            }
        )

        if result["error"]:
            print(f"[FAIL] {entry['name']} -> {result['error']}", file=sys.stderr)
        else:
            print(f"[OK] {entry['name']} status={result['status']} in {result['elapsed']:.2f}s")

    manifest_path = output_root / "_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2))
    print(f"Wrote {len(manifest)} responses under {output_root}")

    return {
        "output_root": str(output_root),
        "manifest_path": str(manifest_path),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Simple ingestion runner")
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
    args = parser.parse_args()

    try:
        run_ingestion(
            collection_path=args.collection,
            env_path=args.env_file,
            output_dir=args.output,
            timeout=args.timeout,
            force_prod=args.force_prod,
        )
    except Exception as exc:
        print(str(exc), file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
