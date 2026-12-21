#!/usr/bin/env bash
# Empaqueta AvanzarFIT para Linux en un .tar.gz con acceso directo.
#
# Uso desde PowerShell, en la carpeta del proyecto:
#   wsl -e bash tool/package_linux.sh
#
# Resultado: dist/AvanzarFIT-<versión>-linux-x64.tar.gz. Para instalarlo en
# un equipo Linux: descomprimir y ejecutar ./install.sh (sin sudo; queda en
# ~/.local).
set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
bash "$SRC/tool/linux_build.sh" release

BUILD="$HOME/dev/AvanzarFIT"
VERSION="$(sed -n 's/^version:[[:space:]]*\([0-9.]*\).*/\1/p' "$SRC/pubspec.yaml")"
NAME="AvanzarFIT-$VERSION-linux-x64"
STAGE="$(mktemp -d)/$NAME"

mkdir -p "$STAGE"
cp -r "$BUILD/build/linux/x64/release/bundle/." "$STAGE/"
cp "$SRC/assets/images/icon_512.png" "$STAGE/avanzarfit.png"

cat > "$STAGE/avanzarfit.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=AvanzarFIT
Comment=Registro de entrenamientos y progreso
Exec=AVANZARFIT_DIR/avanzarfit
Icon=AVANZARFIT_DIR/avanzarfit.png
Terminal=false
Categories=Utility;Sports;
StartupWMClass=com.jlavanzarfit.app
DESKTOP

cat > "$STAGE/install.sh" <<'INSTALL'
#!/usr/bin/env bash
# Instala AvanzarFIT para este usuario en ~/.local (no necesita sudo).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/share/avanzarfit"
mkdir -p "$DEST" "$HOME/.local/share/applications" "$HOME/.local/bin"
cp -r "$HERE/." "$DEST/"
sed "s|AVANZARFIT_DIR|$DEST|g" "$HERE/avanzarfit.desktop" \
  > "$HOME/.local/share/applications/com.jlavanzarfit.app.desktop"
ln -sf "$DEST/avanzarfit" "$HOME/.local/bin/avanzarfit"
echo "AvanzarFIT instalado. Búscalo en el menú de aplicaciones o ejecuta: avanzarfit"
INSTALL
chmod +x "$STAGE/install.sh" "$STAGE/avanzarfit"

mkdir -p "$SRC/dist"
tar -czf "$SRC/dist/$NAME.tar.gz" -C "$(dirname "$STAGE")" "$NAME"
echo ">> Listo: dist/$NAME.tar.gz"
