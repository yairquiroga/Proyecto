# Proyecto: Gestión y Tecnologías de Procesos de Negocio (Flowable)

Este repositorio contiene la implementación y entrega del proyecto de la cátedra de Gestión y Tecnologías de Procesos de Negocio.

---

## 📁 Estructura del Directorio

```text
├── docs/
│   └── enunciado/              # Consignas y especificación formal (ProyectoCursos_V3.pdf)
├── material_catedra/           # Materiales de referencia provistos por el docente
│   ├── bpmn_ejemplos/          # Ejemplos BPMN con compensación
│   ├── codigos_ejemplo/        # Ejemplos de autenticación, JavaDelegate y Listeners
│   └── tips/                   # Guía de despliegue Docker y autenticación REST
├── bpmn/                       # Modelos BPMN 2.0 ejecutables del proceso principal
├── dmn/                        # Tablas de decisión DMN (Regla de Viabilidad < 5 cursos)
├── backend_listeners/          # Código Java de Task Listeners, Execution Listeners y JavaDelegates
├── app_web/                    # Sitio Web (portal de empresas y administración)
├── app_auxiliar_java/          # App de escritorio Java (Preparación de materiales y métricas)
├── app_simulacion_rest/        # Aplicación para simulación de respuestas de empresas vía REST
├── scripts_bd/                 # Scripts SQL DDL y datos de prueba para la BD de la institución
└── mineria_procesos/           # Scripts de análisis y minería de procesos (PM4Py, exportar logs)
```

---

## 📋 Resumen de Entregables Requeridos

1. **Modelo BPMN ejecutable**: Proceso integral de organización de cursos con compensaciones y subprocesos.
2. **Reglas de Negocio (DMN)**: Decisión de viabilidad en base a la concurrencia de cursos activos (< 5).
3. **Base de Datos Institucional**: Empresas solicitantes, cursos e historial vinculado a Flowable ID.
4. **Listeners Java**:
   - `TaskListener` para asignación de tareas por carga de trabajo mínima.
   - `ExecutionListener` para actualizar estado final del curso en la BD.
5. **Aplicaciones Externas**:
   - **Sitio Web**: Solicitud de empresas, portal de seguimiento y gestión para administración/docentes.
   - **App Auxiliar Java**: Preparación de materiales vía API Java y cálculo de métricas históricas.
   - **App Simulación REST**: Simulación de interacciones de empresas (aceptar, rechazar, pedir cambios, nómina, cancelar).
6. **Minería de Procesos**: Extracción de historial a CSV y análisis de variantes con PM4Py.
