cask "giligili" do
  arch arm: "arm64", intel: "x64"

  version "0.1.25"
  sha256 arm:   "7b79a02056778f95bdfd75a22ccf28d6628b6421ead6262814522c97d0aeb8f1",
         intel: "5de09f1d6e6893ba6dd9cba5916e189211b50789946c7b1803dabe9c693d9229"

  url "https://github.com/mengdehong/GiliGili/releases/download/v#{version}/giligili-macos-#{arch}.dmg",
      verified: "github.com/mengdehong/GiliGili/"
  name "GiliGili"
  desc "Native Bilibili client"
  homepage "https://giligili.wenmou.top/"

  depends_on macos: ">= :monterey"

  app "GiliGili.app"
  binary "#{appdir}/GiliGili.app/Contents/MacOS/giligili", target: "gili"
  binary "#{appdir}/GiliGili.app/Contents/MacOS/giligili"

  caveats <<~EOS
    GiliGili is not notarized by Apple. macOS may block the first launch.
    Verify the download source before allowing the app in System Settings.
  EOS
end
