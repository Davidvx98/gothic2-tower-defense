# bash medir.sh "<casos>" [segundos por caso]: mide esos lideres en g2_lider
cd "$(dirname "$0")"; python -I montar.py g2_lider >/dev/null; CASOS="$1" python -I lideres.py g2_lider ${2:-36} && VEL=5 SEG=${SEG:-110} bash lideres.sh
