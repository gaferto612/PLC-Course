#!/usr/bin/env python3
"""Verify every internal link in the built MkDocs site resolves to a real file.

`mkdocs build --strict` only validates links it can parse as Markdown. Anything
written as raw HTML inside a `markdown="0"` block — the landing-page hero
buttons, the roadmap cards, the progress-dashboard table — is opaque to it. Two
separate rounds of dead links shipped that way, so this checks the *output*.

    python .github/scripts/check_links.py _site [--base-path /PLC-Course/]

Root-relative links (`/PLC-Course/...`) are resolved against --base-path, which
defaults to the `site_url` path so the check matches how GitHub Pages serves
the site.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlparse

HREF = re.compile(r'(?:href|src)="([^"]+)"', re.IGNORECASE)
SKIP_SCHEMES = ("http://", "https://", "mailto:", "data:", "javascript:", "tel:", "#")


def site_base_path(site: Path) -> str:
    """Read the deploy sub-path from any canonical link the build emitted.

    A page stored at `sprints/00-orientation/index.html` has canonical
    `<base>/sprints/00-orientation/`, so stripping its own relative directory
    off the canonical path leaves the base — e.g. `/PLC-Course/` on Pages.
    """
    for html in sorted(site.rglob("*.html")):
        m = re.search(
            r'<link[^>]*rel="canonical"[^>]*href="([^"]+)"',
            html.read_text(encoding="utf-8", errors="ignore"),
        )
        if not m:
            continue
        path = urlparse(m.group(1)).path
        rel = html.relative_to(site).as_posix()
        rel = rel[: -len("index.html")] if rel.endswith("index.html") else rel
        if not rel:
            return path or "/"
        if path.endswith(rel):
            return path[: len(path) - len(rel)] or "/"
    return "/"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("site", type=Path)
    ap.add_argument("--base-path", default=None)
    args = ap.parse_args()

    site = args.site.resolve()
    if not site.is_dir():
        sys.exit(f"not a directory: {site}")

    base = args.base_path or site_base_path(site)
    if not base.endswith("/"):
        base += "/"

    broken: list[tuple[str, str]] = []
    pages = 0
    links = 0

    for html in sorted(site.rglob("*.html")):
        pages += 1
        text = html.read_text(encoding="utf-8", errors="ignore")
        for raw in HREF.findall(text):
            if raw.startswith(SKIP_SCHEMES) or not raw.strip():
                continue
            target = unquote(raw.split("#")[0].split("?")[0])
            if not target:
                continue
            links += 1
            if target.startswith("/"):
                # Root-relative: strip the deploy sub-path to get a site path.
                if base != "/" and target.startswith(base):
                    target = target[len(base):]
                elif base != "/":
                    # Points outside the site root entirely.
                    broken.append((html.relative_to(site).as_posix(), raw))
                    continue
                else:
                    target = target.lstrip("/")
                candidate = site / target
            else:
                candidate = html.parent / target
            candidate = Path(candidate)
            if candidate.exists() or (candidate / "index.html").exists():
                continue
            broken.append((html.relative_to(site).as_posix(), raw))

    print(f"pages scanned : {pages}")
    print(f"links checked : {links}")
    print(f"base path     : {base}")
    print(f"broken        : {len(broken)}")

    if broken:
        print("\nBroken internal links:")
        for src, href in broken:
            print(f"  {src}  ->  {href}")
        return 1

    print("\nAll internal links resolve.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
