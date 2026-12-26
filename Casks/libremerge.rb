cask "libremerge" do
  os macos: "dmg", linux: "AppImage"

  version "1.10.0"
  sha256 arm:          "5e52f437951dacac14ccf126af10d6a1ce0c1b8e389bf2726f7a257028747de1",
         intel:        "66f497971959f03a912c08dcaac9ac65c33fb5273e6709e4395e1dc82f6e5dd1",
         arm64_linux:  "1641239c619fb6e9ca270025b66b14e2b5cd2bbd898f5f9f832abf330fab0b77",
         x86_64_linux: "32fc2a5a7da21f84449b4e1fefa735c55d5950dae35c9637f509a6160f2d092e"

  on_macos do
    arch arm: "-arm64", intel: "-x86_64"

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
