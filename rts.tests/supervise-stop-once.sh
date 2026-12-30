echo '--- supervise runs stop only once for once-only services'
rm -rf test.sv/*
catexe test.sv/run <<EOF
#!/bin/sh
exit 0
EOF
catexe test.sv/stop <<EOF
#!/bin/sh
echo stopped >> stop-count
EOF
touch test.sv/down
supervise test.sv &
waitok test.sv
svc -o test.sv
n=0
while svup test.sv && [ $n -lt 10 ]; do
  sleep 1
  n=$((n+1))
done
svc -o test.sv
sleep 3
cat test.sv/stop-count
svc -x test.sv
wait
rm -f test.sv/stop test.sv/stop-count
echo
