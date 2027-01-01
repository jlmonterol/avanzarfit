#!/usr/bin/env bash
# Compila AvanzarFIT para Linux dentro de WSL (Ubuntu).
#
# Uso desde PowerShell, en la carpeta del proyecto:
#   wsl -e bash tool/linux_build.sh           # compila en modo debug y abre la app
#   wsl -e bash tool/linux_build.sh release   # compila en release (sin abrir)
#
# Copia el proyecto al disco de Linux (~/dev/AvanzarFIT) antes de compilar:
# compilar directamente sobre /mnt/g es mucho más lento y da problemas de
# permisos. Instala Flutter en ~/dev/flutter la primera vez.
set -euo pipefail

MODE="${1:-debug}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOME/dev/AvanzarFIT"
FLUTTER_DIR="$HOME/dev/flutter"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo ">> Instalando Flutter (canal estable) en $FLUTTER_DIR"
  mkdir -p "$HOME/dev"
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
  "$FLUTTER_DIR/bin/flutter" config --no-analytics --enable-linux-desktop >/dev/null
fi
export PATH="$FLUTTER_DIR/bin:$PATH"

echo ">> Copiando el proyecto a $DEST"
mkdir -p "$DEST"
rsync -a --delete \
  --exclude build/ --exclude .dart_tool/ --exclude .git/ \
  --exclude android/.gradle/ --exclude '*.iml' \
  "$SRC/" "$DEST/"

cd "$DEST"
flutter --version | sed -n 1p
flutter pub get

if [ "$MODE" = "release" ]; then
  flutter build linux --release
  echo ">> Listo: $DEST/build/linux/x64/release/bundle/avanzarfit"
else
  flutter build linux --debug
  echo ">> Abriendo la app"
  ./build/linux/x64/debug/bundle/avanzarfit
fi
