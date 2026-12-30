echo '--- svc -d stops a restarted service'
rm -rf test.sv/*
catexe test.sv/run <<EOF
#!/bin/sh
exec sleep 999
EOF
supervise test.sv &
waituntil svup test.sv
svc -d test.sv
n=0
while svup test.sv && [ $n -lt 10 ]; do
  sleep 1
  n=$((n+1))
done
svup test.sv; echo $?
svc -u test.sv
waituntil svup test.sv
svc -d test.sv
n=0
while svup test.sv && [ $n -lt 10 ]; do
  sleep 1
  n=$((n+1))
done
svup test.sv; echo $?
svc -x test.sv
wait
echo

echo '--- svscan exits after running stop scripts'
mkdir service svc0
catexe svc0/run <<EOF
#!/bin/sh
exec sleeper
EOF
catexe svc0/stop <<EOF
#!/bin/sh
sleep 3
echo stop ran >> output
EOF
ln -s `pwd`/svc0 service/
svscan `pwd`/service >svscan.log 2>&1 &
svscanpid=$!
waitok svc0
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
  cat svc0/output
fi
rm -r svc0 service svscan.log
echo
