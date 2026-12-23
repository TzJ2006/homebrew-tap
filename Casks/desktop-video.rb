cask "desktop-video" do
  version "6.0"
  sha256 "cece622230c4147782929d4213367142f0b105037310db8496645ec42dc9998e"

  url "https://github.com/TzJ2006/desktop-video-wallpaper-for-mac/releases/download/V#{version}/DesktopVideoV#{version.tr('.', '-')}.dmg"
  name "Desktop Video"
  desc "Dynamic wallpapers from videos, images, GIFs and web pages"
  homepage "https://github.com/TzJ2006/desktop-video-wallpaper-for-mac"

  depends_on macos: ">= :sonoma"

  app "Desktop Video.app"
end
