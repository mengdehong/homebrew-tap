cask "giligili" do
  arch arm: "arm64", intel: "x64"

  version "0.2.0"
  sha256 arm:   "72ff0decd48bd8680f65dd962b2f2ef406d9c8e0258c6b403b80e15fb35ec5d3",
         intel: "58d35f19378aa0427b4f0bba380b983b7207209d3eadf806b5c57c1722834829"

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
    case "$1" in
      tui|web) exec "$app/Contents/MacOS/giligili" "$@" ;;
    esac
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
    echo 'Usage: gili [tui [ARGS...] | web [ARGS...] | --open-file PATH | URL]' >&2
    exit 2
  SH
  generated_script "gili", content: launcher

  bin = HOMEBREW_PREFIX/"bin"
  local_bin = Pathname(Dir.home)/".local/bin"
  executable = appdir/"GiliGili.app/Contents/MacOS/giligili"
  appdir_option = " --appdir=#{Shellwords.escape(appdir.to_s)}" unless appdir.to_s == "/Applications"
  preflight_steps do
    run "/bin/sh", args: ["-c", <<~SH, "giligili", bin]
      for name in gili giligili; do
        if [ -e "$1/$name" ] || [ -L "$1/$name" ]; then
          echo "$1/$name already exists. Move it before installing GiliGili." >&2
          exit 1
        fi
      done
    SH
    unless ARGV.intersect?(%w[--adopt --force -f])
      if_path_exists executable do
        warn <<~EOS
          GiliGili.app already exists. To keep it and let Homebrew manage it, run:
            brew install --cask --adopt#{appdir_option} mengdehong/tap/giligili
        EOS
      end
    end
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
