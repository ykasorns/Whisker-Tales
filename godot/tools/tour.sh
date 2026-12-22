# usage: tour.sh name fresh|keep steps... (each tour has its own save, so several run at once)
. "$(dirname "$0")/env.sh"; o=$S/t_$1; rm -rf $o; mkdir -p $o; f=""; [ "$2" = fresh ] && f=--fresh; n=$1; shift 2
perl -e 'alarm 95; exec @ARGV' $GD --path . --resolution ${RES:-540x1080} res://tests/tour.tscn -- --test --save=$n $f $BIG $o "$@" 2>&1 | grep -iE "error|warn|at:" | grep -v "RID\|leaked\|still in use\|_free_rids\|core/io/resource.cpp\|object.cpp" | sort | uniq -c | head -12
$V - $o <<'P'
import glob,sys
from PIL import Image
fs=sorted(glob.glob(sys.argv[1]+'/*.png'));a=[Image.open(f) for f in fs]
if a:
    w=400;h=round(a[0].height*w/a[0].width);c=5;im=Image.new('RGB',(c*(w+4),-(-len(a)//c)*(h+4)))
    for i,x in enumerate(a): im.paste(x.resize((w,h)),(i%c*(w+4),i//c*(h+4)))
    im.save(sys.argv[1]+'.png')
P
