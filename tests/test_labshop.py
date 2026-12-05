"""Vérifie la réponse de LabShop en passant par Nginx ou l'ALB."""

import argparse
import json
import sys
from urllib.error import URLError
from urllib.request import urlopen


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base_url", help="URL de l'ALB ou de Nginx, avec http:// ou https://")
    args = parser.parse_args()
    if not args.base_url.startswith(("http://", "https://")):
        parser.error("Indique une URL qui commence par http:// ou https://.")

    url = args.base_url.rstrip("/") + "/api/health"
    try:
        with urlopen(url, timeout=10) as response:
            status = response.status
            body = json.load(response)
    except (URLError, OSError, ValueError) as exc:
        print(f"ÉCHEC {url} - {exc}", file=sys.stderr)
        return 1

    if status != 200 or not isinstance(body, dict) or (
        body.get("status"), body.get("service")
    ) != ("ok", "labshop"):
        print(f"ÉCHEC {url} - HTTP {status}, réponse {body!r}", file=sys.stderr)
        return 1

    print(f"OK {url} - HTTP 200, LabShop répond")
    return 0


if __name__ == "__main__":
    sys.exit(main())
