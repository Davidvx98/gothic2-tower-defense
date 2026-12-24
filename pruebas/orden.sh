# bash orden.sh "tecla enter" "espera 2" "cap uno.png" "banco 7" "vel 4" "fin"...: las hace en orden la partida abierta con abre.sh
cd "$(dirname "$0")"; for x in "$@"; do echo "$x" >> pv.txt; done; t=$(wc -l < pv.txt); h() { cat pv.txt.hecho 2>/dev/null | grep . || echo 0; }
for i in $(seq 1 ${MAX:-200}); do [ "$(h)" -ge "$t" ] && break; sleep .25; done; echo "hechas $(h) de $t"
