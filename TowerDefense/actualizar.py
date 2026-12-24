"""python actualizar.py mod|graficos "nota del cambio": sube al Workshop lo que haya en Content/ del mod ya publicado. Con Steam abierto."""
import os
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent
JUEGO = Path(os.environ.get("GOTHIC2", "D:/SteamLibrary/steamapps/common/Gothic II"))
IDIOMAS = "English,German,Polish,Russian,Italian,Czech,French,Spanish,Ukrainian,Romanian,Hungarian,Simplified Chinese"
numero, carpeta, etiquetas, mas = {
    "mod": (3862063439, RAIZ, "Standalone,Fun," + IDIOMAS, [f"--modinilanguages={RAIZ / 'idiomas.yaml'}"]),
    "graficos": (3861936370, RAIZ.parent / "TowerDefense_Graficos", "Addon,Visual", []),
}[sys.argv[1]]
sys.exit(subprocess.run([str(JUEGO / "launcher/GothicSteamWorkshopUploader.exe"), "update", "--game=g2", f"--mod={numero}", f"--tags={etiquetas}",
                         f"--content={carpeta / 'Content'}", f"--preview={carpeta / 'preview.jpg'}", f"--changenote={sys.argv[2]}", *mas],
                        cwd=JUEGO / "launcher", stdin=subprocess.DEVNULL).returncode)
