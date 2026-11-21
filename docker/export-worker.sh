#!/bin/sh
# Laço do serviço export-worker da homologação (RF62, RN50, ADR backend 0027), o mesmo do serviço
# export-cron do Compose. Sem ele nenhum PDF do relatório da orientação é gerado.
#   send_report_exports             a cada ciclo          (3 s, para a tela acompanhar a geração)
#   remove_expired_report_exports   a cada 1200 ciclos    (cerca de 1 h)
# Uma falha de um comando nunca derruba o laço. EXPORT_WORKER_CYCLE_SECONDS existe para testar o
# script com ciclos curtos.
set -u

cycle_seconds="${EXPORT_WORKER_CYCLE_SECONDS:-3}"
cycle=0

while true; do
    python manage.py send_report_exports || true
    if [ $((cycle % 1200)) -eq 0 ]; then
        python manage.py remove_expired_report_exports || true
    fi
    cycle=$((cycle + 1))
    sleep "$cycle_seconds"
done
