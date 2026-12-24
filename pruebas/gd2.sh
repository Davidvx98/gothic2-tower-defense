# bash gd2.sh <carpeta con ddraw.dll> <nombre> [segundos] ["capturas"] [ajustes ini extra]: arranca el mod con ese renderizador en g2_steam; dice si cae y a cuantos fps va
cd "$(dirname "$0")"; Y=g2_steam/system
rm -rf $Y/GD3D11 $Y/gd3d11 $Y/ddraw.dll $Y/Log.txt $Y/GDX_* $Y/dxcompiler.dll $Y/dxil.dll; [ "$1" = nada ] || { cp -r "$1"/. $Y/; mkdir -p $Y/GD3D11; [ -d "cache_$2" ] && cp -r "cache_$2" $Y/GD3D11/cache; printf "[General]\r\nEnableInactiveFpsLock=0\r\nFpsLimit=0\r\nEnableAutoupdates=0\r\n[Display]\r\nVSync=0\r\nWidth=1024\r\nHeight=768\r\n$5" > $Y/GD3D11/UserSettings.ini; }
FPS=1 SINLOG=1 CAP="$4" python -I rapido.py "$(cygpath -w "$PWD/g2_steam")" gd_$2.log $3 -game:99_TowerDefense.ini -nomenu > gd_$2.sal 2>&1
[ -d $Y/GD3D11/cache ] && { rm -rf "cache_$2"; cp -r $Y/GD3D11/cache "cache_$2"; }
echo "== $2: $(grep -o 'fps por segundo.*' gd_$2.sal | cut -c17-400)"; grep -v 'transp\|fps por\|captura' gd_$2.sal | tail -1
