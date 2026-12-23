cask "eyecareamber" do
  version "1.2.1"
  sha256 "9d80ad74114be82ded15732ee279ac09f83f40f52f34ba70fd24e52328a07543"

  url "https://github.com/TzJ2006/EyeCareAmber/releases/download/v#{version}/Amber-#{version}-universal.zip"
  name "Amber"
  desc "Menu bar app for scheduled screen dimming and color temperature adjustment"
  homepage "https://github.com/TzJ2006/EyeCareAmber"

  depends_on macos: ">= :sequoia"

  app "Amber.app"

  uninstall quit: "com.amber.eyecare"
end
