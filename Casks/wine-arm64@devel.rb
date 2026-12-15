cask "wine-arm64@devel" do
  version "12.0-rc2"
  sha256 "c31340e9dcfd11e8d1623d18f8f04930976679699b702c146ccc9ee54d1925ee"

  url "https://github.com/iagodpassos/wine-macos-arm64/releases/download/v#{version}/wine-devel-#{version}-macos-arm64.tar.xz"
  name "Wine ARM64 (devel)"
  desc "Run Windows programs natively on Apple silicon, with FEX for x86 code"
  homepage "https://github.com/iagodpassos/wine-macos-arm64"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+(?:-rc\d+)?)$/i)
    strategy :github_latest
  end

  conflicts_with cask: [
    "wine-stable",
    "wine@devel",
    "wine@staging",
  ]
  depends_on arch: :arm64
  depends_on macos: :golden_gate # the arm64 loader needs macOS 27 or later

  %w[
    msidb
    msiexec
    notepad
    regedit
    regsvr32
    wine
    wineboot
    winecfg
    wineconsole
    winedbg
    winefile
    winemine
    winepath
    wineserver
  ].each do |b|
    binary "wine-devel-#{version}-macos-arm64/bin/#{b}"
  end

  # No ~/.wine: the prefix belongs to the user and outlives any build of Wine.
  zap trash: "~/Library/Saved Application State/io.github.iagodpassos.wine.savedState"

  caveats <<~EOS
    Unofficial build of Wine, not endorsed by WineHQ. Start with a new prefix
    rather than one made by an x86_64 build of Wine:
      WINEPREFIX=~/.wine-arm64 wine program.exe
  EOS
end
