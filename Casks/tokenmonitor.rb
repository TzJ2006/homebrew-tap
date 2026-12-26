cask "tokenmonitor" do
  version "0.26.0"
  sha256 "3e0d4d41bd48e1f1f5b7cb4b72802053195942f88c17de9475c20f4544a33dc8"

  url "https://github.com/Michael-OvO/TokenMonitor/releases/download/v#{version}/TokenMonitor_#{version}_aarch64.dmg"
  name "TokenMonitor"
  desc "Menu bar app that tracks AI coding token usage, cost and rate limits"
  homepage "https://github.com/Michael-OvO/TokenMonitor"

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "TokenMonitor.app"

  uninstall quit: "com.tokenmonitor.app"

  caveats <<~EOS
    TokenMonitor has no Apple notarization, so macOS may report it as damaged.
    If you trust this release, clear the quarantine flag once:
      xattr -cr "#{appdir}/TokenMonitor.app"
  EOS
end
