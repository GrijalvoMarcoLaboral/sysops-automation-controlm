#!/bin/bash

# Configuración del archivo de log
LOG_FILE="/var/log/sysops_monitor.log"

# Función para simular la ejecución de un Job
simulate_job_execution() {
    local job_name=$1
    local exit_code=$2
    # Generamos el timestamp en el momento exacto de la ejecución
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    if [ "$exit_code" -ne 0 ]; then
        echo "[$timestamp] ERROR: Job '$job_name' falló con código de salida $exit_code." >> "$LOG_FILE"
        logger -p local0.err "ControlM_Simulation: Job '$job_name' failed with exit code $exit_code."
        generate_incident_data "$job_name" "$exit_code"
    else
        echo "[$timestamp] SUCCESS: Job '$job_name' se ejecutó correctamente." >> "$LOG_FILE"
    fi
}

# Función para estructurar los datos del ticket de incidente
generate_incident_data() {
    local job_name=$1
    local error_code=$2
    
    # Agrupamos los comandos para abrir el archivo de log una sola vez (Buenas prácticas ShellCheck)
    {
        echo "--- DATOS PARA GENERACIÓN DE TICKET ---"
        echo "Asunto: Fallo en Job crítico $job_name"
        echo "Severidad: Alta"
        echo "Detalle técnico: Código de error $error_code detectado en el flujo de mallas."
        echo "---------------------------------------"
    } >> "$LOG_FILE"
}

# --- Simulación de ejecuciones ---
# (Corregido: Nombre de la función separado de los argumentos por un espacio)
simulate_job_execution "Job_Facturacion_Mensual" 0
simulate_job_execution "Job_Carga_DataWarehouse" 1
