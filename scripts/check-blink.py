"""Validate Blink's native matcher against the locked checkout.

Blink v1.10.2 checks download=false before accepting a release-tag marker.
During sync only, verify the downloaded binary and translate its matching
release tag into the exact commit marker Blink accepts for offline loading.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import subprocess
import sys
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("--prepare", action="store_true", help="normalize a verified release marker")
args = parser.parse_args()
home = Path.home()
config = Path(os.environ.get("XDG_CONFIG_HOME", home / ".config"))
data = Path(os.environ.get("XDG_DATA_HOME", home / ".local/share"))
plugin = data / "nvim/lazy/blink_cmp"
release = plugin / "target/release"
marker = release / "version"
extension = ".dylib" if platform.system() == "Darwin" else ".so"
library = release / ("libblink_cmp_fuzzy" + extension)
checksum = library.with_name(library.name + ".sha256")
expected = json.loads((config / "nvim/lazy-lock.json").read_text())["blink_cmp"]["commit"]

def git(*arguments):
    return subprocess.run(["git", "-C", str(plugin), *arguments],
                          capture_output=True, text=True).stdout.strip()

def write_marker(value):
    release.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=release, delete=False) as tmp:
        tmp.write(value)
        name = tmp.name
    os.replace(name, marker)

def fail(reason):
    print(f"Blink native matcher: {reason}", file=sys.stderr)
    if args.prepare and (library.exists() or marker.exists()) and git("rev-parse", "HEAD") == expected:
        # Force the explicit downloader to replace an invalid artifact rather
        # than mistakenly accepting a manually placed library.
        write_marker("invalid")
    sys.exit(1)

if git("rev-parse", "HEAD") != expected:
    fail("plugin checkout differs from lockfile")
if not library.is_file() or not marker.is_file():
    fail("native library or revision marker missing")
version = marker.read_text()
tag = git("describe", "--tags", "--exact-match", "HEAD")
if version != expected and (not args.prepare or not tag or version != tag):
    fail(f"revision marker {version!r} does not match locked commit")
if checksum.is_file():
    try:
        digest = checksum.read_text().split()[0]
    except IndexError:
        fail("empty checksum")
    if hashlib.sha256(library.read_bytes()).hexdigest() != digest:
        fail("binary checksum mismatch")
elif version != expected:
    fail("release checksum missing")
if args.prepare and version != expected:
    write_marker(expected)
    print("Blink native matcher: verified release, recorded locked commit")
