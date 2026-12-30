"""Verify the published files through the same links as the reader."""
from html.parser import HTMLParser
from io import BytesIO
from pathlib import Path
import re
import subprocess
import sys
from urllib.request import urlopen
from xml.etree import ElementTree
from zipfile import ZipFile

import pymupdf


class Downloads(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "a" and "download" in attrs:
            self.links.append(attrs.get("href"))


def read(name):
    if root.startswith("https://"):
        with urlopen(root.rstrip("/") + "/" + name, timeout=60) as response:
            return response.read()
    return (Path(root) / name).read_bytes()


def git(*args):
    return subprocess.check_output(["git", "-C", "build/handbook", *args], text=True)


def require(condition, message):
    if not condition:
        raise SystemExit(message)


root = sys.argv[1]
require(re.search(rb'<a href="\./userhb/ili24/"\s+class="component-card-default-link"', read("index.html")),
        "Wrong handbook default")
for page in ("refhb/main", "ilitransformer/main", "ili2db/release/5.5.1", "ili2db/release/5.2.2"):
    require(read(page + "/index.html"), page)
for branch, label in (("ili23", "ILI 2.3"), ("ili24", "ILI 2.4 (Entwurf)")):
    folder = f"userhb/{branch}/"
    links = Downloads()
    links.feed(read(folder + "index.html").decode())
    pdf_name, docx_name = f"userhb-{branch}.pdf", f"userhb-{branch}.docx"
    require(len(links.links) == 2 and set(links.links) == {pdf_name, docx_name}, folder)
    author = re.search(r"^:author: (.+)$", git("show", branch + ":docs/master.adoc"), re.M)[1]
    sha = git("log", "-1", "--format=%h", branch, "--", "docs").strip()
    with pymupdf.open(stream=read(folder + pdf_name), filetype="pdf") as pdf:
        cover = pdf[0].get_text()
        require(all(t in cover for t in (label, author, sha, "INTERLIS Benutzerhandbuch")), cover)
        text = "".join(page.get_text() for page in pdf)
        require(len(re.findall(r"Abbildung\s+\d+\.", text)) >= 68, branch + " PDF figures")
    with ZipFile(BytesIO(read(folder + docx_name))) as docx:
        require(docx.testzip() is None, branch + " damaged DOCX")
        xml = ElementTree.fromstring(docx.read("word/document.xml"))
        paragraphs = ["".join(t.text or "" for t in p.iterfind(".//{*}t"))
                      for p in xml.iterfind(".//{*}p")]
        require(paragraphs[:3] == ["INTERLIS Benutzerhandbuch", author, label], str(paragraphs[:3]))
        require(sum(t.startswith("Abbildung ") for t in paragraphs) >= 68, branch + " DOCX figures")
    print(label, sha, *links.links)
