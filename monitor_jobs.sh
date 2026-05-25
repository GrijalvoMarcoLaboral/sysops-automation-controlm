#!/bin/bash

LOG_FILE="/var/log/sysops_monitor.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

simulate_job_execution() {
    local job_name=$1
    local exit_code=$2

    if [ "$exit_code" -ne 0 ]; then
        echo "[$TIMESTAMP] ERROR: Job '$job_name' falló con código de salida $exit_code." >> "$LOG_FILE"
        logger -p local0.err "ControlM_Simulation: Job '$job_name' failed with exit code $exit_code."
        generate_incident_data "$job_name" "$exit_code"
    else
        echo "[$TIMESTAMP] SUCCESS: Job '$job_name' se ejecutó correctamente." >> "$LOG_FILE"
    fi
}

generate_incident_data() {
    local job_name=$1
    local error_code=$2
    
    echo "--- DATOS PARA GENERACIÓN DE TICKET ---" >> "$LOG_FILE"
    echo "Asunto: Fallo en Job crítico $job_name" >> "$LOG_FILE"
    echo "Severidad: Alta" >> "$LOG_FILE"
    echo "Detalle técnico: Código de error $error_code detectado en el flujo de mallas." >> "$LOG_FILE"
    echo "---------------------------------------" >> "$LOG_FILE"
}

# Simulación de ejecuciones
simulate_job_execution"Job_Facturacion_Mensual" 0
simulate_job_execution"Job_Carga_DataWarehouse" 1
