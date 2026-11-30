#!/bin/sh
#
# (c) 2026, Roberto A. Foglietta <roberto.foglietta@gmail.com>, MIT license
#
# Do summary: sh dolists.sh logs_dir [dest_dir]
# Comparison: diff dest_dir_1 dest_dir_2
#
################################################################################

path=${1:-}
dest=${2:-}
test -d "$path" || { return 1 2>&-; }
test -n "$dest" || dest=$path 
test -d "$dest" || mkdir -p $dest
dirs=$(find $path -type d | sed -e "s,$path/,," | grep -v $path)
for d in $dirs; do
  grep -E "SUCCESS|FAILED" $path/$d/stats.txt | sort -n > $dest/$d.lst
  echo $dest/$d.lst
done
if [ "$dest" != "$path" ]; then
  cp -f $path/result.txt $dest/
  echo $dest/result.txt
fi
