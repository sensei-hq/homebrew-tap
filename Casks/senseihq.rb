# Homebrew cask for the Sensei desktop app (.app bundle).
# Depends on the sensei formula for CLI tools (senseid, sensei-mcp).
#
# Usage:
#   brew tap sensei-hq/tap
#   brew trust sensei-hq/tap        # Homebrew 7+: once per machine
#   brew install --cask sensei-hq/tap/senseihq

cask "senseihq" do
  version "0.29.3"

  # Universal binary — runs natively on both Apple Silicon and Intel
  url "https://github.com/sensei-hq/sensei-releases/releases/download/v#{version}/Sensei_#{version}_universal.dmg"
  sha256 "8ed6e906b920b82785f245ab33f5fb84edc2a9907b9025d83edb2edfe77b5bb5"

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
