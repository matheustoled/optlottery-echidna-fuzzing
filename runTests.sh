#!/bin/bash
mkdir -p resultados
while read f c; do
  echo "=== $f"
  echidna testes/$f --contract $c --config config.yaml --format text 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -v '\[status\]' > resultados/${f%.sol}.txt
  grep -E 'echidna_' resultados/${f%.sol}.txt
done < tests.txt
