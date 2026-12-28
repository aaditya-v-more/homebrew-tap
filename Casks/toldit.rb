cask "toldit" do
  version "2.6.0"
  sha256 "32816a3ea252f4632948b01e14589152a8a1cb5b26049635bae86af40b6edf53"

  url "https://tinkerfold.com/download/toldit/#{version}/ToldIt.zip"
  name "ToldIt"
  desc "Reads books and comics aloud and follows along on the page"
  homepage "https://tinkerfold.com/toldit"

  depends_on macos: :sonoma

  app "ToldIt.app"

  # The app is ad-hoc signed rather than notarised, and macOS refuses a
  # quarantined app that is not notarised. Clearing the attribute Homebrew sets
  # on the download is what a user would otherwise type by hand.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/ToldIt.app"],
        must_succeed: false
  end

  # Unpacked books, plugin settings, the reading position in each book, and the
  # cookies and other HTTP state macOS keeps for the app.
  zap trash: [
    "~/Library/Application Support/ToldIt",
    "~/Library/Caches/ToldIt",
    "~/Library/Caches/com.tinkerfold.toldit",
    "~/Library/HTTPStorages/com.tinkerfold.toldit",
    "~/Library/Logs/ToldIt",
    "~/Library/Preferences/com.tinkerfold.toldit.plist",
    "~/Library/Saved Application State/com.tinkerfold.toldit.savedState",
    "~/Library/WebKit/com.tinkerfold.toldit",
  ]
end
