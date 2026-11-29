#!/bin/sh
set -eu

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
install_dir="$HOME/Applications/EarConvert.app"
bin_dir="$HOME/.local/bin"
if [ -e "$install_dir" ] || [ -L "$install_dir" ]; then
    printf '%s\n' "An installation already exists at $install_dir. Run uninstall.sh first."
    exit 1
fi
# A earconvert link left by an earlier EarConvert whose app is gone (moved to the Trash instead of uninstall.sh) is replaced.
# Anything else at that path isn't ours and stays.
stale_link=false
if [ -L "$bin_dir/earconvert" ] && [ ! -e "$bin_dir/earconvert" ]; then
    case $(readlink "$bin_dir/earconvert") in
        */EarConvert.app/Contents/MacOS/earconvert-cli) stale_link=true ;;
    esac
fi
if [ "$stale_link" = false ] && { [ -e "$bin_dir/earconvert" ] || [ -L "$bin_dir/earconvert" ]; }; then
    printf '%s\n' "$bin_dir/earconvert already exists. Remove or rename it before installing EarConvert."
    exit 1
fi
test -x "$source_dir/EarConvert.app/Contents/MacOS/EarConvert"
mkdir -p "$HOME/Applications" "$bin_dir"
/usr/bin/ditto "$source_dir/EarConvert.app" "$install_dir"
# ditto keeps the download's quarantine flag: macOS would then start EarConvert from a translocated copy and could stop
# the earconvert command without a word (#316).
/usr/bin/xattr -dr com.apple.quarantine "$install_dir" 2>/dev/null || true
if [ "$stale_link" = true ]; then
    rm -f -- "$bin_dir/earconvert"
    printf '%s\n' "Replaced the earconvert link left by an earlier installation."
fi
ln -s "$install_dir/Contents/MacOS/earconvert-cli" "$bin_dir/earconvert"
printf '%s\n' "Installed $install_dir" "CLI: $bin_dir/earconvert (add $bin_dir to PATH if needed)."
printf '%s\n' 'Open EarConvert from Applications. Grant Accessibility and Finder Automation access when requested.'
printf '%s\n' 'If EarConvert is already listed and switched on under Accessibility, remove it with the - button and add it again with +.'
