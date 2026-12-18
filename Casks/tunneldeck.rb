cask "tunneldeck" do
  version "0.1.1"
  sha256 "d9a149e2b82541af9d6d9e94066b4f6503e29beb1d6e52f002675336c7bbd44f"

  url "https://github.com/iagodpassos/TunnelDeck/releases/download/v#{version}/TunnelDeck-#{version}.dmg"
  name "TunnelDeck"
  desc "Connect several VPNs side by side, each with its own routes and DNS"
  homepage "https://github.com/iagodpassos/TunnelDeck"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "TunnelDeck.app"
  binary "#{appdir}/TunnelDeck.app/Contents/MacOS/tunneldeckctl"

  # An upgrade runs these as well, so the service and its tunnels stay: the
  # app, reopened, asks for Update… instead
  uninstall quit: "io.github.iagodpassos.tunneldeck"

  # what Contents/Resources/uninstall-helper.sh does, the tunnels ended first
  zap launchctl: "io.github.iagodpassos.tunneldeck.daemon",
      script:    {
        executable:   "/Library/PrivilegedHelperTools/io.github.iagodpassos.tunneldeck.daemon",
        args:         ["--stop-all"],
        sudo:         true,
        must_succeed: false,
      },
      delete:    [
        "/Library/Application Support/TunnelDeck",
        "/Library/LaunchDaemons/io.github.iagodpassos.tunneldeck.daemon.plist",
        "/Library/Logs/TunnelDeck",
        "/Library/PrivilegedHelperTools/io.github.iagodpassos.tunneldeck.daemon",
        "/var/run/tunneldeck",
      ],
      trash:     [
        "~/Library/Application Support/TunnelDeck",
        "~/Library/WebKit/io.github.iagodpassos.tunneldeck",
      ]

  caveats <<~EOS
    Open TunnelDeck and choose Install… (Update… after an upgrade): its service
    asks for an administrator's password.

    The VPN clients come from Homebrew, for instance:
      brew install openvpn openfortivpn openconnect strongswan

    `brew uninstall` leaves the service and its tunnels running. To remove the
    service and keep your connections, first run:
      sudo #{appdir}/TunnelDeck.app/Contents/Resources/uninstall-helper.sh
    `brew uninstall --zap` removes the service and your connections.
  EOS
end
