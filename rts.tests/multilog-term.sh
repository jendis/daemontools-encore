echo '--- multilog exits on TERM with a partial final line'
mkdir service svc5 svc5/log
catexe svc5/run <<EOF
#!/bin/sh
printf partial-no-newline
exec sleep 999
EOF
catexe svc5/log/run <<EOF
#!/bin/sh
exec multilog ./main
EOF
ln -s `pwd`/svc5 service/
svscan `pwd`/service >svscan.log 2>&1 &
svscanpid=$!
waitok svc5 svc5/log
kill $svscanpid
n=0
while kill -0 $svscanpid 2>/dev/null && [ $n -lt 20 ]; do
  sleep 1
  n=$((n+1))
done
if kill -0 $svscanpid 2>/dev/null; then
  echo 'svscan failed to exit'
  kill -9 $svscanpid
  wait $svscanpid 2>/dev/null
else
  wait $svscanpid
  echo 'svscan exited'
  cat svc5/log/main/current
fi
rm -r svc5 service svscan.log
echo
