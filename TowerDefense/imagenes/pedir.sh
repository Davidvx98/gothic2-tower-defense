#!/bin/bash
# bash pedir.sh [TD_X.png ...]: pide a Codex (gpt-6-luna) las imagenes que se nombren, o las que falten, una sesion por imagen a la vez.
# Luego: python pantallas.py (en la carpeta de arriba) las convierte en texturas del juego.
cd "$(dirname "$0")"; mkdir -p registro
CODEX="${CODEX:-$(cygpath "$(powershell -NoProfile -Command "(Get-AppxPackage OpenAI.Codex).InstallLocation" | tr -d '\r')")/app/resources/codex.exe}"
"$CODEX" --version || { echo "No encuentro Codex"; exit 1; }
if [ $# -gt 0 ]; then faltan=("$@"); else mapfile -t faltan < <(cut -d' ' -f1 lista.txt | while read -r f; do [ -f "$f" ] || echo "$f"; done); fi
echo "a pedir: ${faltan[*]}"
for f in "${faltan[@]}"; do
  { cat encargo.md; grep "^$f " lista.txt; } | "$CODEX" exec -m gpt-6-luna -s workspace-write --skip-git-repo-check -C "$(cygpath -w "$PWD")" -i referencias/estilo_gothic2.png -i referencias/campo.png -o "registro/$f.txt" - > "registro/$f.log" 2>&1 &
done; wait; ls -la *.png; tail -n 2 registro/*.txt
