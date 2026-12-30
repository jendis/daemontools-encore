echo '--- multilog exits on TERM with a partial final line'
mkdir service svc5 svc5/log
catexe svc5/run <<EOF
#!/bin/sh
printf 'first\npartial-no-newline'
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
waituntil grep -q first svc5/log/main/current 2>/dev/null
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

echo '--- multilog exits on TERM with a leaked final-line writer'
mkdir service svc6 svc6/log
catexe svc6/run <<EOF
#!/bin/sh
printf 'second\npartial-leaked'
sleep 5 &
sleep 5
EOF
catexe svc6/log/run <<EOF
#!/bin/sh
exec multilog ./main
EOF
ln -s `pwd`/svc6 service/
svscan `pwd`/service >svscan.log 2>&1 &
svscanpid=$!
waitok svc6 svc6/log
waituntil grep -q second svc6/log/main/current 2>/dev/null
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
  cat svc6/log/main/current
fi
rm -r svc6 service svscan.log
echo
