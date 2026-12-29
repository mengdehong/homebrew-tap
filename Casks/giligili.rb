cask "giligili" do
  arch arm: "arm64", intel: "x64"

  version "0.1.25"
  sha256 arm:   "7b79a02056778f95bdfd75a22ccf28d6628b6421ead6262814522c97d0aeb8f1",
         intel: "5de09f1d6e6893ba6dd9cba5916e189211b50789946c7b1803dabe9c693d9229"

  url "https://github.com/mengdehong/GiliGili/releases/download/v#{version}/giligili-macos-#{arch}.dmg"
  name "GiliGili"
  desc "Native Bilibili client"
  homepage "https://giligili.wenmou.top/"

  auto_updates true
  depends_on macos: :monterey

  app "GiliGili.app"

  launcher = <<~SH
    #!/bin/sh
    app=#{Shellwords.escape((appdir/"GiliGili.app").to_s)}
    if [ "$#" -eq 0 ]; then
      exec /usr/bin/open -a "$app"
    fi
    if [ "$#" -eq 2 ] && [ "$1" = --open-file ] && [ -n "$2" ]; then
      case "$2" in
        /*) file=$2 ;;
        *) file=$PWD/$2 ;;
      esac
      exec /usr/bin/open -a "$app" "$file"
    fi
    if [ "$#" -eq 1 ]; then
      case "$1" in
        [Bb][Ii][Ll][Ii][Bb][Ii][Ll][Ii]://*|[Ff][Ii][Ll][Ee]://*) exec /usr/bin/open -a "$app" -u "$1" ;;
      esac
    fi
    echo 'Usage: gili [--open-file PATH | URL]' >&2
    exit 2
  SH
  generated_script "gili", content: launcher

  bin = HOMEBREW_PREFIX/"bin"
  local_bin = Pathname(Dir.home)/".local/bin"
  executable = appdir/"GiliGili.app/Contents/MacOS/giligili"
  preflight_steps do
    run "/bin/sh", args: ["-c", <<~SH, "giligili", bin]
      for name in gili giligili; do
        if [ -e "$1/$name" ] || [ -L "$1/$name" ]; then
          echo "$1/$name already exists. Move it before installing GiliGili." >&2
          exit 1
        fi
      done
    SH
  end

  postflight_steps do
    symlink "gili", "bin/gili", target_base: :homebrew_prefix, remove_on_uninstall: true
    symlink "gili", "bin/giligili", target_base: :homebrew_prefix, remove_on_uninstall: true
    run "/bin/sh", args: ["-c", <<~SH, "giligili", executable, local_bin], writable_paths: [local_bin]
      bin="$2"
      owner="$bin/.giligili-launcher"
      [ -L "$owner" ] && [ "$owner" -ef "$1" ] || exit 0
      for name in gili giligili; do
        if [ "$(/usr/bin/readlink "$bin/$name")" = .giligili-launcher ]; then
          /bin/unlink "$bin/$name"
        fi
      done
      /bin/unlink "$owner"
    SH
  end

  caveats <<~EOS
    GiliGili is not notarized by Apple. macOS may block the first launch.
    Verify the download source before allowing the app in System Settings.
  EOS
end
