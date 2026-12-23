# store.sh: candidate pictures for the store in both languages, full size -> $S/t_st?_<lang>/*.png; then pick them in store_art.py
. "$(dirname "$0")/env.sh"; export BIG=--big; T="$(dirname "$0")/tour.sh"
C=('set:runs=30' 'set:lv=22' 'set:xp=200' 'set:yarn=640' 'set:buttons=14' 'set:treats=86' 'set:open=10' 'set:won=[2,2,1,1,1,1,1,1,1,0]' 'set:best=[8,8,8,8,8,8,8,8,8,3]' 'set:quilt={"y_quick":3,"y_open":1,"k_tight":3,"k_grip":1,"k_crit":2,"p_soft":3,"p_claw":1}' 'set:friends={"chick":6,"mouse":5,"seal":3,"turtle":4,"piglet":2,"owl":5,"pup":7,"fennec":2,"dragonet":5}' 'set:gear={"hat3":[2,0],"scarf2":[2,0],"mitt1":[3,0]}' 'set:worn={"hat":3,"scarf":2,"mitt":1}' 'set:sewing={"claw":9,"thread":9,"heart":12}' 'set:trials={"cave":[3,3,3],"vault":[3,2],"meteor":[3,3],"picnic":[3,3,1]}' 'set:seen={"tap":true}')
for l in th en; do
bash $T sta_$l fresh "set:lang=\"$l\"" "${C[@]}" 'set:with=["pup","dragonet"]' home:3 wait:2 shot:a chapter:0 page:7 wait:1 perk:bounce perk:bounce play:3 shot:b play:2 shot:c chapter:3 page:8 wait:2 play:4 shot:d play:2 shot:e &
bash $T stb_$l fresh "set:lang=\"$l\"" "${C[@]}" 'set:with=["pup","chick"]' home:4 screen:dungeon wait:1 shot:a screen:friends wait:1 shot:b trial:vault,2 wait:2 play:4 shot:c play:2 shot:d trial:picnic,3 wait:2 play:5 shot:e &
bash $T stc_$l fresh "set:lang=\"$l\"" "${C[@]}" 'set:with=["owl","chick"]' home:4 screen:contents wait:1 shot:a chapter:9 page:8 wait:2 play:5 shot:b play:2 shot:c chapter:6 page:7 wait:1 play:5 shot:d screen:grow wait:1 shot:e &
wait; done
