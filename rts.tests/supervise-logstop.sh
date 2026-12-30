echo '--- supervise stops a log with a partial final line on svc -dx'
rm -rf test.sv/*
catexe test.sv/run <<EOF
#!/bin/sh
printf 'hello\npartial'
exec sleep 999
EOF
catexe test.sv/log <<'EOF'
#!/bin/sh
exec multilog ./main
EOF
supervise test.sv >supervise.log 2>&1 &
supervisepid=$!
waitok test.sv
waituntil grep -q hello test.sv/main/current 2>/dev/null
svc -dx test.sv
n=0
while kill -0 $supervisepid 2>/dev/null && [ $n -lt 15 ]; do
  sleep 1
  n=$((n+1))
done
if kill -0 $supervisepid 2>/dev/null; then
  echo 'supervise failed to exit'
  kill -9 $supervisepid
  wait $supervisepid 2>/dev/null
else
  wait $supervisepid
  echo 'supervise exited'
  cat test.sv/main/current
fi
rm -f test.sv/run test.sv/log
rm -rf test.sv/main supervise.log
echo

echo '--- supervise stops a log with a leaked final-line writer on svc -dx'
rm -rf test.sv/*
catexe test.sv/run <<EOF
#!/bin/sh
printf 'again\npartial-leak'
sleep 5 &
sleep 5
EOF
catexe test.sv/log <<'EOF'
#!/bin/sh
exec multilog ./main
EOF
supervise test.sv >supervise.log 2>&1 &
supervisepid=$!
waitok test.sv
waituntil grep -q again test.sv/main/current 2>/dev/null
svc -dx test.sv
n=0
while kill -0 $supervisepid 2>/dev/null && [ $n -lt 15 ]; do
  sleep 1
  n=$((n+1))
done
if kill -0 $supervisepid 2>/dev/null; then
  echo 'supervise failed to exit'
  kill -9 $supervisepid
  wait $supervisepid 2>/dev/null
else
  wait $supervisepid
  echo 'supervise exited'
  cat test.sv/main/current
fi
rm -f test.sv/run test.sv/log
rm -rf test.sv/main supervise.log
echo

echo '--- supervise exits on svc -x after run exits by itself'
rm -rf test.sv/*
catexe test.sv/run <<EOF
#!/bin/sh
sleep 2
EOF
catexe test.sv/log <<'EOF'
#!/bin/sh
exec multilog ./main
EOF
supervise test.sv >supervise.log 2>&1 &
supervisepid=$!
waitok test.sv
svc -x test.sv
n=0
while kill -0 $supervisepid 2>/dev/null && [ $n -lt 15 ]; do
  sleep 1
  n=$((n+1))
done
if kill -0 $supervisepid 2>/dev/null; then
  echo 'supervise failed to exit'
  kill -9 $supervisepid
  wait $supervisepid 2>/dev/null
else
  wait $supervisepid
  echo 'supervise exited'
fi
rm -f test.sv/run test.sv/log
rm -rf test.sv/main supervise.log
echo
