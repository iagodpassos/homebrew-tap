cask "libremerge" do
  os macos: "dmg", linux: "AppImage"

  version "1.8.0"
  sha256 arm:          "78e408002bb270c70c4b23ce9959fa8a6df70dd3d17bf0d15c1a48131189b86e",
         intel:        "78e408002bb270c70c4b23ce9959fa8a6df70dd3d17bf0d15c1a48131189b86e",
         arm64_linux:  "77e4e89d3b18d6b4240d90bc11c01da9f5a1050ce9da4817edfae6fed399034e",
         x86_64_linux: "a154491a449f315729ffc76f05ed246f903d516af32cf4a81106cf22b8177a3b"

  on_macos do
    depends_on macos: :sonoma

    app "LibreMerge.app"

    zap trash: [
      "~/Library/Application Scripts/org.libremerge.LibreMerge.FinderSync",
      "~/Library/Containers/org.libremerge.LibreMerge.FinderSync",
      "~/Library/Preferences/com.libremerge.LibreMerge.plist",
      "~/Library/Preferences/org.libremerge.LibreMerge.plist",
      "~/Library/Saved Application State/org.libremerge.LibreMerge.savedState",
    ]
  end
  on_linux do
    arch arm: "-aarch64", intel: "-x86_64"

    app_image "LibreMerge-#{version}#{arch}.AppImage", target: "LibreMerge.AppImage"
    # `libremerge` on PATH (git mergetool, terminal use). The DSL does not
    # expose appimagedir, so the wrapper finds the AppImage at run time:
    # ~/Applications, or an --appimagedir set in HOMEBREW_CASK_OPTS
    command_wrapper "libremerge", content: <<~'SH'
      #!/bin/sh
      dir="$HOME/Applications"
      for opt in $HOMEBREW_CASK_OPTS; do
        case "$opt" in
          --appimagedir=*) dir="${opt#--appimagedir=}" ;;
        esac
      done
      case "$dir" in "~"*) dir="$HOME${dir#\~}" ;; esac
      exec "$dir/LibreMerge.AppImage" "$@"
    SH

    # the AppImage adds itself to the applications menu (a desktop entry and
    # icons under ~/.local/share) and, from 1.8.0, registers the context
    # menu of Dolphin, Nemo and Nautilus (the files of Options > Shell
    # Integration, the Dolphin service menu of 1.5 to 1.7 gone); failing
    # never fails the install. Install
    # steps run sandboxed with a stand-in $HOME (~ resolves there too), so the
    # real data directory is spelled from the user name, reaches the AppImage
    # as the working directory and --data-home=. points it there; homes
    # outside /home fall back to the command in the caveats
    postflight_steps do
      run "LibreMerge.AppImage",
          base:           :appimagedir,
          args:           ["--install-desktop-integration", "--data-home=."],
          env:            { "APPIMAGE_EXTRACT_AND_RUN" => "1" },
          chdir:          "/home/{{user}}/.local/share",
          must_succeed:   false,
          writable_paths: [
            "/home/{{user}}/.local/share/applications",
            "/home/{{user}}/.local/share/icons",
            "/home/{{user}}/.local/share/kio/servicemenus",
            "/home/{{user}}/.local/share/nemo/actions",
            "/home/{{user}}/.local/share/nautilus-python/extensions",
            "/home/{{user}}/.local/share/libremerge",
          ]
    end

    uninstall_preflight_steps do
      run "LibreMerge.AppImage",
          base:           :appimagedir,
          args:           ["--remove-desktop-integration", "--data-home=."],
          env:            { "APPIMAGE_EXTRACT_AND_RUN" => "1" },
          chdir:          "/home/{{user}}/.local/share",
          must_succeed:   false,
          writable_paths: [
            "/home/{{user}}/.local/share/applications",
            "/home/{{user}}/.local/share/icons",
            "/home/{{user}}/.local/share/kio/servicemenus",
            "/home/{{user}}/.local/share/nemo/actions",
            "/home/{{user}}/.local/share/nautilus-python/extensions",
            "/home/{{user}}/.local/share/libremerge",
          ]
    end

    zap trash: [
      "~/.config/LibreMerge",
      "~/.local/share/applications/libremerge.desktop",
      "~/.local/share/icons/hicolor/*/apps/libremerge.png",
      "~/.local/share/kio/servicemenus/libremerge-shell-*.desktop",
      "~/.local/share/kio/servicemenus/libremerge.desktop",
      "~/.local/share/libremerge",
      "~/.local/share/nautilus-python/extensions/libremerge.py",
      "~/.local/share/nemo/actions/libremerge-*.nemo_action",
    ]

    caveats <<~EOS
      The AppImage needs glibc 2.35 or newer (Debian 12+, Ubuntu 22.04+,
      Fedora 36+, Arch). It lives in ~/Applications and runs from the
      terminal as:
        libremerge
      It is added to the applications menu and to the context menu of
      Dolphin, Nemo and Nautilus (Options > Shell Integration); if it does
      not show up there, run once:
        libremerge --install-desktop-integration
    EOS
  end

  url "https://github.com/iagodpassos/libremerge/releases/download/v#{version}/LibreMerge-#{version}#{arch}.#{os}"
  name "LibreMerge"
  desc "Diff and merge tool for files, folders and CSV tables (WinMerge engine, Qt UI)"
  homepage "https://github.com/iagodpassos/libremerge"
end
