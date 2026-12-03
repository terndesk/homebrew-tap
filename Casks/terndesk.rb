# Homebrew cask for the universal (Apple Silicon + Intel) Mac app that
# .github/workflows/release.yml publishes on the public releases repo.
# Lives in the tap terndesk/homebrew-tap as Casks/terndesk.rb:
#   brew install --cask terndesk/tap/terndesk
# Update with packaging/bump.sh <version>. Never push the all-zero placeholder checksum.
cask "terndesk" do
  version "1.0.10"
  sha256 "f69b713a9cc880b249bcae653e8b2dfe9cb78b0837da3c3c7c182a228b6105aa"

  url "https://github.com/terndesk/tern-releases/releases/download/v#{version}/Terndesk-mac.dmg"
  name "Terndesk"
  desc "Keyboard-first email for Gmail, Outlook and IMAP that stays on your computer"
  homepage "https://terndesk.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  # The bundle keeps the original product name (docs/decisions.md §14).
  app "Tern.app"

  # The "start at login" agent (tauri-plugin-autostart, MacosLauncher::LaunchAgent) is labelled
  # with the product name, "Tern"; its plist is removed by zap below.
  uninstall launchctl: "Tern",
            quit:      "com.terndesk.mail"

  # Mail database, settings, caches and the "start at login" agent. Sign-in tokens live in the
  # login keychain (service com.terndesk.mail) and are left for the user to remove. The
  # dev.tern.mail paths are what versions up to 0.2.8 left under the bundle identifier they had:
  # the first start of a later one moves the data folder and the log, and macOS keeps the rest.
  zap trash: [
    "~/Library/Application Support/com.terndesk.mail",
    "~/Library/Application Support/dev.tern.mail",
    "~/Library/Application Support/tern",
    "~/Library/Caches/com.terndesk.mail",
    "~/Library/Caches/dev.tern.mail",
    "~/Library/HTTPStorages/com.terndesk.mail",
    "~/Library/HTTPStorages/dev.tern.mail",
    "~/Library/LaunchAgents/Tern.plist",
    "~/Library/Logs/com.terndesk.mail",
    "~/Library/Logs/dev.tern.mail",
    "~/Library/Preferences/com.terndesk.mail.plist",
    "~/Library/Preferences/dev.tern.mail.plist",
    "~/Library/Saved Application State/com.terndesk.mail.savedState",
    "~/Library/Saved Application State/dev.tern.mail.savedState",
    "~/Library/WebKit/com.terndesk.mail",
    "~/Library/WebKit/dev.tern.mail",
  ]

  caveats <<~EOS
    The app is installed as Tern.app; its name in the window and menus is Terndesk.
    The app updates itself. To update through Homebrew instead, run `brew upgrade --cask --greedy terndesk`.
    Sign-in tokens are kept in the login keychain and are not removed by `brew uninstall --zap`.
  EOS
end
