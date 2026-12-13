cask "codex-graft" do
  version "0.3.0"
  sha256 "49328ef2f1751c300033ad5142429f976022a20dd6e56462c9302def0929bc1e"

  url "https://github.com/aaditya-v-more/homebrew-tap/releases/download/codex-graft-v#{version}/Codex-Graft-#{version}-mac-arm64.zip"
  name "Codex Graft"
  desc "Manage shared accounts across Codex apps and the command line"
  homepage "https://github.com/aaditya-v-more/homebrew-tap"

  livecheck do
    url "https://raw.githubusercontent.com/aaditya-v-more/homebrew-tap/main/updates/codex-graft.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Codex Graft.app"

  uninstall quit: "com.aadityamore.codexgraft"

  # Profiles under Application Support contain user-owned conversations.
  zap trash: [
    "~/Library/Caches/com.aadityamore.codexgraft",
    "~/Library/HTTPStorages/com.aadityamore.codexgraft",
    "~/Library/Preferences/com.aadityamore.codexgraft.plist",
  ]

  caveats <<~EOS
    Codex Graft uses your Codex installation. Desktop features need ChatGPT for Mac.
    The app is ad hoc signed and has no Apple notarization. macOS may require
    approval in System Settings > Privacy & Security.
  EOS
end
