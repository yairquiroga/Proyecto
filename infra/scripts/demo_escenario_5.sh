#!/usr/bin/env bash
# =============================================================================
# Demostración interactiva del Escenario 5: Límite de cursos en ejecución (DMN)
# =============================================================================
set -e

BASE_URL="http://localhost:8080/flowable-ui/process-api"
AUTH="admin:test"

echo "======================================================================="
echo "   DEMOSTRACIÓN ESCENARIO 5: REGLA DE NEGOCIO DMN DE VIABILIDAD"
echo "======================================================================="
echo ""
echo "Regla: Si cantidadCursosEnDesarrollo < 5  -> esViable = true"
echo "       Si cantidadCursosEnDesarrollo >= 5 -> esViable = false (Rechazo inmediato)"
echo ""

echo "Paso 1: Registrando 5 cursos activos que ya pasaron por 'Habilitar acceso'..."
PIDS=()
for i in {1..5}; do
  RESP=$(curl -s -u "$AUTH" -X POST "$BASE_URL/runtime/process-instances" \
    -H "Content-Type: application/json" \
    -d "{\"processDefinitionKey\":\"Process_Curso\",\"variables\":[{\"name\":\"empresaId\",\"value\":1},{\"name\":\"nombreTematica\",\"value\":\"Curso en Ejecución Activo #$i\"},{\"name\":\"cursoEnDesarrollo\",\"value\":true}]}")
  PID=$(echo "$RESP" | grep -o '"id":"[^"]*' | head -n1 | cut -d'"' -f4)
  PIDS+=("$PID")
done
echo "   -> 5 cursos activos con 'cursoEnDesarrollo = true' listos en el motor."
echo ""

echo "Paso 2: Una empresa intenta solicitar un NUEVO curso (el 6to)..."
NUEVA_RESP=$(curl -s -u "$AUTH" -X POST "$BASE_URL/runtime/process-instances" \
  -H "Content-Type: application/json" \
  -d '{"processDefinitionKey":"Process_Curso","variables":[{"name":"empresaId","value":1},{"name":"nombreTematica","value":"Curso de IA (Rechazado por Cupo Lleno)"}]}')
NUEVA_ID=$(echo "$NUEVA_RESP" | grep -o '"id":"[^"]*' | head -n1 | cut -d'"' -f4)
echo "   -> Solicitud recibida con Instancia ID: $NUEVA_ID"
echo ""

sleep 1

echo "Paso 3: Verificando el resultado evaluado por Flowable DMN..."
ESTADO=$(curl -s -u "$AUTH" "$BASE_URL/history/historic-process-instances/$NUEVA_ID")
END_ACT=$(echo "$ESTADO" | grep -o '"endActivityId":"[^"]*' | cut -d'"' -f4)

echo "   -> Actividad de fin: $END_ACT (FinNoViable: Solicitud no viable)"
echo ""
echo "Variables registradas en la instancia:"
curl -s -u "$AUTH" "$BASE_URL/history/historic-variable-instances?processInstanceId=$NUEVA_ID" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for item in data.get('data', []):
    v = item.get('variable', {})
    if v.get('name') in ['cantidadCursosEnDesarrollo', 'esViable', 'nombreTematica']:
        print(f'     • {v[\"name\"]}: {v[\"value\"]}')
"

echo ""
echo "En los logs del motor Flowable se ejecutó el Service Task de notificación:"
docker logs --tail 5 proyecto-cursos-dev-flowable-1 2>&1 | grep "NO_VIABLE" | tail -n 1

echo ""
read -p "Presioná ENTER para limpiar las 5 instancias simuladas del motor..."

for pid in "${PIDS[@]}"; do
  curl -s -u "$AUTH" -X DELETE "$BASE_URL/runtime/process-instances/$pid" > /dev/null 2>&1 || true
done
echo "Instancias temporales eliminadas. Motor limpio."
echo "======================================================================="
