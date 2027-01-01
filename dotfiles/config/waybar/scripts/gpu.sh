#!/usr/bin/env bash
# Один постоянный процесс nvidia-smi вместо двух новых каждые 5 секунд
exec nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits -l 3 |
awk -F', ' '{
  printf "{\"text\":\"󰢮 GPU %d%% %d°C\",\"class\":\"%s\"}\n", $1, $2, ($2 >= 80 ? "hot" : "normal"); fflush()
}'
