"""Check the website pages without installing anything.

Run from the site root:  python3 tools/check-site.py

Checks every page for: a title, a meta description, a Content-Security-Policy
meta tag, no inline <script>, style attributes, or on* handlers, and that every
local link, asset, and #anchor resolves. Exits 1 if anything fails.
"""
import os
import re
import sys
from html.parser import HTMLParser

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP_DIRS = {"builder", "builder-src", "tools", ".git"}


class PageParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs = []
        self.ids = set()
        self.problems = []
        self.has_title = False
        self.has_description = False
        self.has_csp = False
        self._in_title = False
        self.title_text = ""

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a:
            self.ids.add(a["id"])
        if tag == "title":
            self._in_title = True
        if tag == "meta":
            if a.get("name") == "description" and a.get("content"):
                self.has_description = True
            if (a.get("http-equiv") or "").lower() == "content-security-policy":
                self.has_csp = True
        if tag == "script" and not a.get("src"):
            self.problems.append("inline <script>")
        if "style" in a:
            self.problems.append(f"style attribute on <{tag}>")
        if any(name.startswith("on") for name, _ in attrs):
            self.problems.append(f"inline event handler on <{tag}>")
        for name in ("href", "src"):
            value = a.get(name)
            if value:
                self.refs.append(value)

    def handle_endtag(self, tag):
        if tag == "title":
            self._in_title = False

    def handle_data(self, data):
        if self._in_title and data.strip():
            self.has_title = True


def is_external(ref):
    return ref.startswith(("http:", "https:", "mailto:", "tel:", "data:")) or ref.startswith("[")


def main():
    pages = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS and not d.startswith(".")]
        for name in filenames:
            if name.endswith(".html"):
                pages.append(os.path.relpath(os.path.join(dirpath, name), ROOT))
    parsed = {}
    failures = []
    for page in sorted(pages):
        with open(os.path.join(ROOT, page), encoding="utf-8") as handle:
            parser = PageParser()
            parser.feed(handle.read())
        parsed[page] = parser
        for problem in parser.problems:
            failures.append(f"{page}: {problem}")
        if not parser.has_title:
            failures.append(f"{page}: missing <title>")
        if not parser.has_description:
            failures.append(f"{page}: missing meta description")
        if not parser.has_csp:
            failures.append(f"{page}: missing Content-Security-Policy meta tag")

    for page, parser in parsed.items():
        for ref in parser.refs:
            if is_external(ref) or ref == "#":
                continue
            path, _, fragment = ref.partition("#")
            if path:
                target = os.path.normpath(os.path.join(os.path.dirname(os.path.join(ROOT, page)), path))
                if not os.path.exists(target):
                    failures.append(f"{page}: missing file for '{ref}'")
                    continue
                if fragment and target.endswith(".html"):
                    target_page = os.path.relpath(target, ROOT)
                    if target_page in parsed and fragment not in parsed[target_page].ids:
                        failures.append(f"{page}: missing anchor '#{fragment}' in {target_page}")
            elif fragment and fragment not in parser.ids:
                failures.append(f"{page}: missing anchor '#{fragment}'")

    for name in sorted(parsed):
        print(f"checked {name}")
    if failures:
        print("\nFAIL")
        for line in failures:
            print(" -", line)
        return 1
    print("\nPASS: all pages have a title, description, and CSP; no inline code; all local links resolve.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
