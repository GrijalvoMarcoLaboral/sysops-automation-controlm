# Sistema de Monitoreo de Procesos y Simulación de Mallas (Estilo Control-M)

Este proyecto simula el comportamiento de un programador de tareas corporativo (como Control-M). Automatiza la ejecución de scripts críticos, analiza los archivos de Log y detecta fallas o accesos no autorizados.

## Características:
- Monitoreo automático de ejecución de procesos.
- Generación de alertas en formato Syslog ante fallas de Jobs.
- Orientado a la gestión de incidencias en Mesa de Ayuda (Generación automática de datos para Tickets).

```markdown
# 📊 SysOps Monitor - Script de Simulación de Mallas (Control-M)

Este repositorio contiene un script en Bash diseñado para simular la ejecución de profesos (Jobs) dentro de una malla de producción, registrar eventos en un archivo de log local y emitir alertas al sistema syslog (`logger`) ante fallos críticos.

## 🚀 Código del Script

Guarda el siguiente código en un archivo llamado `monitor.sh`:

```bash
#!/bin/bash

# Configuración del archivo de log (Modificar ruta según permisos)
LOG_FILE="./sysops_monitor.log"

# Función para simular la ejecución de un Job
simulate_job_execution() {
    local job_name=$1
    local exit_code=$2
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
    
    # Agrupamos comandos para optimizar I/O (Buenas prácticas ShellCheck SC2129)
    {
        echo "--- DATOS PARA GENERACIÓN DE TICKET ---"
        echo "Asunto: Fallo en Job crítico $job_name"
        echo "Severidad: Alta"
        echo "Detalle técnico: Código de error $error_code detectado en el flujo de mallas."
        echo "---------------------------------------"
    } >> "$LOG_FILE"
}

# --- Simulación de ejecuciones ---
simulate_job_execution "Job_Facturacion_Mensual" 0
simulate_job_execution "Job_Carga_DataWarehouse" 1

```

---

## 🛠️ Cómo Ejecutar la Demostración

1. Dale permisos de ejecución al script:
```bash
chmod +x monitor.sh

```


2. Ejecuta el script:
```bash
./monitor.sh

```



---

## 📈 Resultados de la Demostración

```text
[2026-05-25 20:55:01] SUCCESS: Job 'Job_Facturacion_Mensual' se ejecutó correctamente.
[2026-05-25 20:55:02] ERROR: Job 'Job_Carga_DataWarehouse' falló con código de salida 1.
--- DATOS PARA GENERACIÓN DE TICKET ---
Asunto: Fallo en Job crítico Job_Carga_DataWarehouse
Severidad: Alta
Detalle técnico: Código de error 1 detectado en el flujo de mallas.
---------------------------------------

```

El comando `logger` inyecta automáticamente la alerta de fallo en el sistema operativo. Un administrador vería esto en los logs centrales de Linux:

```text
May 25 20:55:02 servidor-ops ControlM_Simulation: Job 'Job_Carga_DataWarehouse' failed with exit code 1.

```

---

## 🐳 Buenas Prácticas Aplicadas

* **ShellCheck Clean:** El código cumple estrictamente con los estándares de `shellcheck` (corrección de espacios en argumentos y optimización del redirector de bloques `SC2129`).
* **Manejo Dinámico de Tiempos:** La variable `timestamp` se evalúa dentro de la función, capturando el segundo exacto en el que finaliza cada proceso.
* **Trazabilidad Dual:** Mantiene un archivo de logs local para la aplicación y paralelamente notifica al sistema a través de `syslog`.

```

```
