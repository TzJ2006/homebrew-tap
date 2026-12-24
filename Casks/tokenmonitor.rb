cask "tokenmonitor" do
  version "0.25.0"
  sha256 "217a3f6554747904fd188cd375da6c225c46aef8817098957582240fce3b255d"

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
