#!/usr/bin/env python3
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Dict, Iterable, List

COLLECTION_PATH = Path("ConsultasEstandarTecnotienda.postman_collection.json")
ENV_PATH = Path(".env")
OUTPUT_PATH = Path("postman_run_results.json")
REQUIRED_HEADERS = ("ConniKey", "ConniToken")
VAR_PATTERN = re.compile(r"{{(\w+)}}")
ALLOWED_HOST = "servicios.siesacloud.com"
DISALLOWED_HOSTS = {"serviciosqa.siesacloud.com"}
DEFAULT_TIMEOUT = 60.0


def load_env(path: Path) -> Dict[str, str]:
    env: Dict[str, str] = {}
    if not path.exists():
        return env
    for raw_line in path.read_text().splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        env[key.strip()] = value.strip()
    return env


def resolve_variables(text: str, env: Dict[str, str]) -> str:
    if not isinstance(text, str):
        return text

    def repl(match: re.Match) -> str:
        key = match.group(1)
        return env.get(key, match.group(0))

    return VAR_PATTERN.sub(repl, text)


def collect_requests(collection: Dict) -> List[Dict]:
    requests: List[Dict] = []

    def walk(items: Iterable[Dict], parents: List[str]) -> None:
        for item in items:
            name = item.get("name", "")
            if "item" in item:
                walk(item["item"], parents + [name])
            elif "request" in item:
                req = item["request"]
                requests.append(
                    {
                        "name": " / ".join(parents + [name]),
                        "method": (req.get("method") or "GET").upper(),
                        "url": req.get("url", {}),
                    }
                )

    walk(collection.get("item", []), [])
    return requests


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


def build_url(url_data: Dict, env: Dict[str, str]) -> str:
    raw = resolve_variables(url_data.get("raw", "") or "", env).strip()
    parts = urllib.parse.urlsplit(raw)
    scheme = parts.scheme or resolve_variables(url_data.get("protocol") or "", env) or "https"
    netloc = parts.netloc
    path = parts.path
    query = parts.query
    fragment = parts.fragment

    segments = url_data.get("path") or []
    if not path and segments:
        normalized_segments = [
            resolve_variables(str(segment), env).strip("/")
            for segment in segments
            if str(segment).strip("/")
        ]
        if normalized_segments:
            path = "/" + "/".join(normalized_segments)

    if path and not path.startswith("/"):
        path = "/" + path

    query_items = url_data.get("query") or []
    if query_items:
        pairs = []
        for item in query_items:
            key = resolve_variables(item.get("key", ""), env)
            value = resolve_variables(item.get("value", ""), env)
            if key == "":
                continue
            if key.lower() == "parametros":
                continue
            pairs.append((key, value))
        if pairs:
            query = "&".join(
                "{}={}".format(
                    urllib.parse.quote(str(k), safe=""),
                    urllib.parse.quote(str(v), safe=""),
                )
                for k, v in pairs
            )
        else:
            query = ""

    final_url = urllib.parse.urlunsplit((scheme, netloc, path, query, fragment))
    return final_url if netloc else raw


def main() -> int:
    env = load_env(ENV_PATH)
    env.update(os.environ)

    auto_convert = str(env.get("FORCE_SIESA_PROD_HOST", "true")).lower() not in {
        "0",
        "false",
        "no",
    }
    timeout_value = env.get("SIESA_REQUEST_TIMEOUT") or env.get("REQUEST_TIMEOUT_SECONDS")
    try:
        request_timeout = float(timeout_value) if timeout_value else DEFAULT_TIMEOUT
    except ValueError:
        sys.stderr.write(
            f"Invalid timeout value '{timeout_value}', falling back to {DEFAULT_TIMEOUT} seconds.\n"
        )
        request_timeout = DEFAULT_TIMEOUT

    missing = [key for key in REQUIRED_HEADERS if not env.get(key)]
    if missing:
        sys.stderr.write(f"Missing required environment variables: {', '.join(missing)}\n")
        return 1

    if not COLLECTION_PATH.exists():
        sys.stderr.write(f"Collection file not found: {COLLECTION_PATH}\n")
        return 1

    with COLLECTION_PATH.open() as handle:
        collection = json.load(handle)

    requests = collect_requests(collection)
    if not requests:
        sys.stderr.write("No requests found in the collection.\n")
        return 1

    headers = {key: env[key] for key in REQUIRED_HEADERS}
    results = []

    started_all = time.time()

    for entry in requests:
        url = build_url(entry["url"], env)
        url = ensure_allowed_host(url, allow_conversion=auto_convert)
        method = entry["method"]
        name = entry["name"]

        req = urllib.request.Request(url=url, method=method)
        for key, value in headers.items():
            req.add_header(key, value)

        started = time.time()
        outcome = {"name": name, "method": method, "url": url}

        try:
            with urllib.request.urlopen(req, timeout=request_timeout) as response:
                body = response.read()
                elapsed = time.time() - started
                preview = body[:200].decode("utf-8", errors="replace")
                outcome.update(
                    {
                        "status": response.status,
                        "ok": 200 <= response.status < 300,
                        "elapsed_seconds": round(elapsed, 3),
                        "body_preview": preview,
                    }
                )
        except urllib.error.HTTPError as err:
            body = err.read() if err.fp else b""
            preview = body[:200].decode("utf-8", errors="replace")
            outcome.update(
                {
                    "status": err.code,
                    "ok": False,
                    "error": f"{err.code} {err.reason}",
                    "body_preview": preview,
                }
            )
        except Exception as exc:
            outcome.update({"status": None, "ok": False, "error": str(exc)})

        results.append(outcome)

        status = outcome.get("status")
        if outcome.get("ok"):
            print(f"[OK ] {status:>3} {name}")
        else:
            label = "ERR" if status is None else "FAIL"
            status_display = status if status is not None else "---"
            error_detail = outcome.get("error", "check body")
            print(f"[{label}] {status_display:>3} {name} -> {error_detail}")

    total_elapsed = round(time.time() - started_all, 3)

    with OUTPUT_PATH.open("w") as handle:
        json.dump(results, handle, indent=2)

    success = sum(1 for item in results if item.get("ok"))
    print(f"\nDetailed results stored in {OUTPUT_PATH}")
    print(f"Successful calls: {success}/{len(results)}")
    print(f"Total elapsed seconds: {total_elapsed}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
