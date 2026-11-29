#!/bin/sh
set -eu

data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
install_dir="$data_dir/earconvert/application"
desktop_file="$data_dir/applications/com.earconvert.app.desktop"
gnome_extension_id="earconvert-donut@earconvert.sh"
gnome_extension_dir="$data_dir/gnome-shell/extensions/$gnome_extension_id"
python3 - "$data_dir" "$install_dir" <<'PY'
import pathlib
import sys

root, target = map(pathlib.Path, sys.argv[1:])
expected = root.resolve() / 'earconvert' / 'application'
if target.is_symlink() or target.resolve() != expected:
    raise SystemExit('Refusing to remove an installation outside its expected directory.')
if (target / '.earconvert-package').read_text(encoding='utf-8').strip() != 'com.earconvert.app':
    raise SystemExit('The directory is not an installation created by EarConvert.')
PY
"$install_dir/EarConvert" --uninstall-cleanup
if [ -f "$gnome_extension_dir/.earconvert-package" ] && [ "$(cat "$gnome_extension_dir/.earconvert-package")" = 'com.earconvert.app' ]; then
    if command -v gnome-extensions >/dev/null 2>&1; then
        gnome-extensions disable "$gnome_extension_id" >/dev/null 2>&1 || true
    fi
    rm -rf -- "$gnome_extension_dir"
fi
if [ -L "$HOME/.local/bin/earconvert" ] && [ "$(readlink "$HOME/.local/bin/earconvert")" = "$install_dir/earconvert-cli" ]; then
    rm -- "$HOME/.local/bin/earconvert"
fi
if [ -f "$desktop_file" ] && grep -q '^X-EarConvert-Managed=true$' "$desktop_file"; then
    rm -- "$desktop_file"
fi
rm -rf -- "$install_dir"
printf '%s\n' 'EarConvert was removed. Your settings and conversion results were kept.'
