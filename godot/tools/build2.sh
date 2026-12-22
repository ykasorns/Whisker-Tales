# build2.sh [names]: models of models2.py, six at a time
. "$(dirname "$0")/env.sh"; cd "$(dirname "$0")"
[ $# -gt 0 ] || set -- $($V -c "import models2;print(*models2.M)")
printf '%s\n' "$@" | xargs -P 6 -n 5 env OMP_NUM_THREADS=1 $V models2.py 2>&1 | grep -v "^$"
