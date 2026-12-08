#!/bin/bash
set -e

echo "=== Initialisation de la base PostGIS Deep_mapping ==="

# 1. Activation de l'extension PostGIS (au cas où elle ne serait pas active)
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE EXTENSION IF NOT EXISTS postgis;
EOSQL

# 2. Liste des scripts SQL du dépôt à exécuter dans l'ordre
BASE_URL="https://githubusercontent.com"

SCRIPTS=(
    "create_session_metadata_table.sql"
    "create_table_GPS_tracks.sql"
    "create_exif_core_metadata_table.sql"
    "create_exif_metadata_table.sql"
    "create_label_table.sql"
    "create_Dublin_Core_metadata.sql"
    "create_geoflow_metadata_table.sql"
    "add_spatial_column.sql"
    "add_spatial_column_exif_metadata.sql"
)

for script in "${SCRIPTS[@]}"; do
    echo "Exécution de : $script"
    curl -sSL "${BASE_URL}/${script}" | psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB"
done

echo "=== Initialisation terminée avec succès ==="
