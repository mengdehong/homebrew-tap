import json
import re
import sys
from pathlib import Path

release = json.load(sys.stdin)
tag = release["tag_name"]
if release["draft"] or release["prerelease"] or not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
    raise SystemExit("Expected a published stable GiliGili release")

cask = Path("Casks/giligili.rb")
version = tag[1:]
if cask.exists():
    current = re.search(r'version "([\d.]+)"', cask.read_text())[1]
    if tuple(map(int, version.split("."))) <= tuple(map(int, current.split("."))):
        sys.exit(0)


def checksum(arch):
    name = f"giligili-macos-{arch}.dmg"
    asset = next((a for a in release["assets"] if a["name"] == name), None)
    if not asset:
        sys.exit(f"Missing {name}")
    digest = re.fullmatch(r"sha256:([0-9a-f]{64})", asset["digest"] or "")
    if not digest or asset["state"] != "uploaded" or asset["size"] <= 0:
        sys.exit(f"Invalid release asset: {name}")
    return digest[1]


cask.write_text(f'''cask "giligili" do
  arch arm: "arm64", intel: "x64"

  version "{version}"
  sha256 arm:   "{checksum('arm64')}",
         intel: "{checksum('x64')}"

  url "https://github.com/mengdehong/GiliGili/releases/download/v#{{version}}/giligili-macos-#{{arch}}.dmg",
      verified: "github.com/mengdehong/GiliGili/"
  name "GiliGili"
  desc "Native Bilibili client"
  homepage "https://giligili.wenmou.top/"

  depends_on macos: ">= :monterey"

  app "GiliGili.app"
  binary "#{{appdir}}/GiliGili.app/Contents/MacOS/giligili", target: "gili"
  binary "#{{appdir}}/GiliGili.app/Contents/MacOS/giligili"

  caveats <<~EOS
    GiliGili is not notarized by Apple. macOS may block the first launch.
    Verify the download source before allowing the app in System Settings.
  EOS
end
''')
