import json
import re
import sys
from pathlib import Path

required = {"giligili-macos-arm64.dmg", "giligili-macos-x64.dmg"}
for release in json.load(sys.stdin):
    tag = release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        continue
    assets = {asset["name"]: asset for asset in release["assets"]}
    if required.issubset(assets):
        break
else:
    raise SystemExit("No published stable release with both macOS disk images")

cask = Path("Casks/giligili.rb")
version = tag[1:]
source = cask.read_text()
current = re.search(r'version "([\d.]+)"', source)[1]
if tuple(map(int, version.split("."))) <= tuple(map(int, current.split("."))):
    sys.exit(0)


def checksum(arch):
    name = f"giligili-macos-{arch}.dmg"
    asset = assets[name]
    digest = re.fullmatch(r"sha256:([0-9a-f]{64})", asset["digest"] or "")
    if not digest or asset["state"] != "uploaded" or asset["size"] <= 0:
        sys.exit(f"Invalid release asset: {name}")
    return digest[1]


updated, count = re.subn(
    r'  version "[\d.]+"\n  sha256 arm:   "[0-9a-f]{64}",\n         intel: "[0-9a-f]{64}"',
    f'''  version "{version}"\n  sha256 arm:   "{checksum('arm64')}",\n         intel: "{checksum('x64')}"''',
    source,
)
if count != 1:
    sys.exit("Unexpected cask format")
cask.write_text(updated)
