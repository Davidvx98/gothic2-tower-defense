@echo off
rem Sube Content\ al Workshop como mod OCULTO: solo lo ves tu, y tras suscribirte aparece en el launcher.
rem Necesita Steam abierto y haber aceptado el acuerdo de suscriptor del Workshop.
cd /d "%~dp0"
"D:\SteamLibrary\steamapps\common\Gothic II\launcher\GothicSteamWorkshopUploader.exe" publish --game=g2 --title="Tower Defense: Protect your Leader" --description="Choose a faction and its leader, hire troops, build towers and defend your leader against eight waves of orcs. Eight factions, four difficulties, own map, music and menu, and 12 languages. Optional modern graphics: enable a D3D11 renderer from the Workshop in the launcher. The menu and ending pictures, parts of the music score, the upscaled textures, the code and the translations were made with the help of AI. First version: if you find a bug, please report it in the comments. Gothic II and its assets belong to their owners." --tags="Standalone,Fun,English,German,Polish,Russian,Italian,Czech,French,Spanish,Ukrainian,Romanian,Hungarian,Simplified Chinese" --content="%cd%\Content" --preview="%cd%\preview.jpg" --modinilanguages="%cd%\idiomas.yaml"
pause
