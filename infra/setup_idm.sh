#!/usr/bin/env bash
set -e

BASE_URL="http://localhost:8080/flowable-ui/process-api/identity"
AUTH="admin:test"

echo "1. Esperando a que Flowable Process/Identity API esté disponible..."
until curl -sf -u "$AUTH" "$BASE_URL/groups" > /dev/null; do
  sleep 2
done
echo "   -> Flowable Identity API activo."

echo "2. Creando grupos..."
curl -s -u "$AUTH" -H "Content-Type: application/json" -X POST "$BASE_URL/groups" \
  -d '{"id":"Administracion","name":"Administración","type":"assignment"}' > /dev/null || true

curl -s -u "$AUTH" -H "Content-Type: application/json" -X POST "$BASE_URL/groups" \
  -d '{"id":"Docentes","name":"Docentes","type":"assignment"}' > /dev/null || true
echo "   -> Grupos 'Administracion' y 'Docentes' creados."

create_user() {
  local id=$1
  local first=$2
  local last=$3
  local email=$4
  local group=$5

  echo "3. Configurando usuario '$id' (grupo: $group)..."
  # Crear usuario (si ya existe devuelve 409, lo ignoramos)
  curl -s -u "$AUTH" -H "Content-Type: application/json" -X POST "$BASE_URL/users" \
    -d "{\"id\":\"$id\",\"firstName\":\"$first\",\"lastName\":\"$last\",\"email\":\"$email\",\"password\":\"test\"}" > /dev/null || true

  # Actualizar datos y contraseña explícitamente
  curl -s -u "$AUTH" -H "Content-Type: application/json" -X PUT "$BASE_URL/users/$id" \
    -d "{\"firstName\":\"$first\",\"lastName\":\"$last\",\"email\":\"$email\",\"password\":\"test\"}" > /dev/null || true

  # Asignar a grupo
  curl -s -u "$AUTH" -H "Content-Type: application/json" -X POST "$BASE_URL/groups/$group/members" \
    -d "{\"userId\":\"$id\"}" > /dev/null || true
}

# Usuarios de Administración
create_user "jefe_admin" "Carlos" "JefeAdmin" "jefe.admin@institucion.edu.ar" "Administracion"
create_user "admin_2" "Ana" "Administrativa" "ana.admin@institucion.edu.ar" "Administracion"

# Usuarios de Docentes
create_user "jefe_docente" "Roberto" "JefeDocente" "jefe.docente@institucion.edu.ar" "Docentes"
create_user "docente1" "Docente" "Uno" "docente1@institucion.edu.ar" "Docentes"
create_user "docente_2" "Lucía" "Docente" "lucia.docente@institucion.edu.ar" "Docentes"
create_user "docente_3" "Diego" "Docente" "diego.docente@institucion.edu.ar" "Docentes"

echo "4. Habilitando privilegios de acceso a aplicaciones (Task / IDM / REST)..."
docker exec -i proyecto-cursos-dev-postgres-1 psql -U flowable -d flowable << 'EOF'
DELETE FROM act_id_priv_mapping
WHERE group_id_ = 'Docentes'
  AND priv_id_ IN (
      SELECT id_ FROM act_id_priv WHERE name_ = 'access-modeler'
  );

INSERT INTO act_id_priv_mapping (id_, priv_id_, group_id_)
SELECT gen_random_uuid()::text, p.id_, g.gid
FROM act_id_priv p
CROSS JOIN (VALUES ('Administracion'), ('Docentes')) AS g(gid)
WHERE p.name_ IN ('access-task', 'access-idm', 'access-rest-api')
  AND NOT EXISTS (
    SELECT 1 FROM act_id_priv_mapping m
    WHERE m.priv_id_ = p.id_ AND m.group_id_ = g.gid
  );

INSERT INTO act_id_priv_mapping (id_, priv_id_, group_id_)
SELECT gen_random_uuid()::text, p.id_, 'Administracion'
FROM act_id_priv p
WHERE p.name_ = 'access-modeler'
  AND NOT EXISTS (
    SELECT 1 FROM act_id_priv_mapping m
    WHERE m.priv_id_ = p.id_ AND m.group_id_ = 'Administracion'
  );
EOF

echo "¡Usuarios, contraseñas y permisos actualizados con éxito! (Contraseña: test)"
