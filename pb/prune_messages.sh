#!/bin/bash
#i=1141
tenpot=1000
messtr=MESSAGE_

for (( i=1141 ; i>0 ; i-- ))
 do
 
  if (( i<tenpot ))
   then
    messtr="$messtr"0
    tenpot=$(( tenpot / 10 ))
   fi
  
  grepme="$messtr"$i
  
  if grep "$grepme" *.pb *.pbi levelgeneration/*.pbi > /dev/null
   then
    grepme=xxx
   else
    echo "dead string: "$grepme
    for f in languages/*/language.txt
     do 
      grep -v $grepme $f >$f".new"
      rm $f
      mv $f".new" $f 
     done
  fi
 done
