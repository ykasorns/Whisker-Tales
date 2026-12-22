# bots.sh runs: one process per chapter and power
. "$(dirname "$0")/env.sh"; N=${1:-20}
for j in "0 1.0" "0 1.3" "1 1.0" "1 1.4" "1 1.8" "2 1.4" "2 1.8" "2 2.4"; do set -- $j; $GD --headless --path . -s tests/bots.gd -- $1 $N $2 2>&1 | grep -E "ch[0-9]|ERROR" & done | sort; wait
