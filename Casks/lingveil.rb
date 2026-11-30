cask "lingveil" do
  version "0.2.7"
  sha256 "a736c9b081de56899835114329cff07e81404f0547b096e8a0fbd23cbd4cf49a"

  url "https://tinkerfold.com/download/lingveil/#{version}/Lingveil-#{version}-mac.zip"
  name "Lingveil"
  desc "Translates text on screen in place, matching each app's colors and type"
  homepage "https://tinkerfold.com/#lingveil"

  livecheck do
    url("https://tinkerfold.com/lingveil/latest.json")
    strategy :json do |json|
      json.dig("mac", "version")
    end
  end

  auto_updates true
  depends_on macos: :sequoia

  app "Lingveil.app"

  # The published app uses an Apple Development certificate. The tap clears
  # quarantine on the installed bundle so it can open without a Gatekeeper prompt.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/Lingveil.app"],
        must_succeed: false
  end

  # A bundle-ID quit can close a different copy, even if it starts during
  # uninstall. Let the user quit the managed copy so model downloads can pause.
  uninstall early_script: {
    executable: "/bin/sh",
    args:       ["-s", "--", "#{appdir}/Lingveil.app/Contents/MacOS/Lingveil"],
    input:      <<~SH,
      executable=$1
      [ -f "$executable" ] || exit 0
      current_uid=$(/usr/bin/id -u) || exit 1
      candidates=$(/usr/bin/pgrep -x Lingveil) || {
        [ "$?" -eq 1 ] && exit 0
        exit 1
      }
      for pid in $candidates; do
        running=$(/bin/ps -ww -p "$pid" -o comm= 2>/dev/null) || continue
        case "$running" in
          /*) [ "$running" -ef "$executable" ] || continue ;;
          *)
            # lsof can identify a relative launch, but only for the current user.
            owner=$(/bin/ps -p "$pid" -o uid=) || continue
            if [ "$owner" -ne "$current_uid" ]; then
              echo "Cannot identify the Lingveil copy in another account. Quit it there and retry." >&2
              exit 1
            fi
            /usr/sbin/lsof -nP -a -p "$pid" -d txt -t -- "$executable" >/dev/null 2>&1 || continue ;;
        esac
        echo "Lingveil is using $executable. Choose Quit Lingveil in that copy and retry." >&2
        exit 1
      done
      exit 0
    SH
  }

  # Downloaded translation models and voices (these run to gigabytes), the voice
  # plugin registrations and list, settings including any Google Cloud or DeepL
  # key, download caches and crash reports. A voice plugin's own files belong to
  # whatever installed it.
  zap trash: [
    "~/Library/Application Support/CrashReporter/Lingveil_*.plist",
    "~/Library/Application Support/Lingveil",
    "~/Library/Caches/com.aadityavmore.lingveil",
    "~/Library/HTTPStorages/com.aadityavmore.lingveil",
    "~/Library/Logs/DiagnosticReports/Lingveil-*.ips",
    "~/Library/Preferences/com.aadityavmore.lingveil.plist",
  ]
end
