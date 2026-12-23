# [EXTRA="days=1 keep=1"] career.sh "seeds" "reacts": whole playthroughs side by side, one summary line each
. "$(dirname "$0")/env.sh"
for r in ${2:-12 26}; do for x in ${1:-1 2 3 4}; do
$GD --headless --path . res://tests/career.tscn -- --test --save=career_${r}_$x --fresh seed=$x react=$r $EXTRA 2>&1 | grep -E "^ch|total|STUCK|GAVE|ERROR" > $S/car_${r}_$x.txt & done; done; wait
for r in ${2:-12 26}; do for x in ${1:-1 2 3 4}; do echo "react $r seed $x tries: $(grep -oE 'tries +[0-9]+' $S/car_${r}_$x.txt | awk '{printf "%s ",$2}') | $(tail -1 $S/car_${r}_$x.txt) $(grep -cE 'STUCK|ERROR|GAVE' $S/car_${r}_$x.txt) bad"; done; done
awk '/^ch/{k=$1;t[k]+=$3;n[k]++;b[k]+=substr($0,index($0,"boss")+4,4);p[k]+=substr($0,index($0,"page")+4,4);if($3>m[k])m[k]=$3} END{for(k in t)printf "%s mean tries %.1f worst %d page %.0fs boss %.0fs\n",k,t[k]/n[k],m[k],p[k]/n[k],b[k]/n[k]}' $S/car_*.txt | sort
