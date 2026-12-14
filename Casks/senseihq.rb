# Homebrew cask for the Sensei desktop app (.app bundle).
# Depends on the sensei formula for CLI tools (senseid, sensei-mcp).
#
# Usage:
#   brew tap sensei-hq/tap
#   brew trust sensei-hq/tap        # Homebrew 7+: once per machine
#   brew install --cask sensei-hq/tap/senseihq

cask "senseihq" do
  version "0.29.14"

  # Universal binary — runs natively on both Apple Silicon and Intel
  url "https://github.com/sensei-hq/sensei-releases/releases/download/v#{version}/Sensei_#{version}_universal.dmg"
  sha256 "695367b3c32c56c8e28963cf0cbd0a82b9484e9c217d813b3bbe6dfc9d9ee1fc"

  name "Sensei"
  desc "AI development intelligence desktop app"
  homepage "https://sensei-hq.com/sensei"

  depends_on formula: "sensei"

  app "Sensei.app"

  zap trash: [
    "~/.sensei",
    "~/Library/Application Support/com.senseihq.desktop",
    "~/Library/Caches/com.senseihq.desktop",
    "~/Library/Logs/com.senseihq.desktop",
    "~/Library/Preferences/com.senseihq.desktop.plist",
    "~/Library/Saved Application State/com.senseihq.desktop.savedState",
  ]
end
