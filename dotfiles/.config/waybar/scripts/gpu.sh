#!/usr/bin/env bash
# Один постоянный процесс nvidia-smi вместо двух новых каждые 5 секунд
exec nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total \
  --format=csv,noheader,nounits -l 3 |
awk -F', ' '{
  printf "{\"text\":\"󰢮 %d%% %d°C\",\"tooltip\":\"VRAM %.1f / %.1f ГиБ\",\"class\":\"%s\"}\n",
         $1, $2, $3/1024, $4/1024, ($2 >= 80 ? "hot" : "normal"); fflush()
}'
