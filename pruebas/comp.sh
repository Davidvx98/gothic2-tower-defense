#!/bin/bash
# bash comp.sh <copia g2...>  -> compila; dice OK o el error con su linea
cd "$(dirname "$0")"; g=$1; r=$g/_work/Data/Scripts/_compiled/GOTHIC.DAT; a=$(stat -c %Y "$r" 2>/dev/null || echo 0); sleep 1
python -I compilar.py "$(cygpath -w "$PWD/$g")" $g.comp.log 60 -game:99_TowerDefense.ini -zreparse -zlog:9,s
if grep -E '^Fatal' $g.comp.log | head -3 | cut -c1-200 | grep .; then grep 'Parse\.\.\.' $g.comp.log | tail -1 | cut -c1-80; exit 1; fi
[ "$(stat -c %Y "$r")" -gt "$a" ] && python -I "${TD:-../TowerDefense}/parchear.py" "$r" && echo "OK: GOTHIC.DAT nuevo" || { echo "GOTHIC.DAT NO se ha regenerado"; exit 1; }
