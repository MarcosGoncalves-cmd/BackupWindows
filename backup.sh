#!/bin/bash

SOURCE_DIR="$1"
BACKUP_ROOT="$2"
RETENTION_DAYS="$3"

if [ -z "$SOURCE_DIR" ] || [ -z "$BACKUP_ROOT" ] || [ -z "$RETENTION_DAYS" ]; then
  echo "Uso: $0 <origem> <raiz_destino> <retencao_dias>"
  echo "Exemplo: $0 /var/www /mnt/backups 7"
  exit 1
fi

SOURCE_DIR=$(readlink -f "$SOURCE_DIR")
BACKUP_ROOT=$(readlink -f "$BACKUP_ROOT")

CURRENT_DATE=$(date +%Y-%m-%d_%Hh%Mm%Ss)
CURRENT_DIR="${BACKUP_ROOT}/${CURRENT_DATE}"
LATEST_LINK="${BACKUP_ROOT}/latest"

echo "Iniciando backup de $SOURCE_DIR para $CURRENT_DIR..."

mkdir -p "$BACKUP_ROOT"

# rsync --link-dest:
# -a: Modo "archive", preserva tudo
# --delete: Deleta arquivos no destino se sumiram da origem
# --link-dest: (Absoluto) Aponta para o último backup.
#             Arquivos iguais não serão copiados, serão "linkados"
rsync -a --delete \
  --link-dest="$LATEST_LINK" \
  "$SOURCE_DIR/" \
  "$CURRENT_DIR"

echo "Backup concluído."

# -nfs: (n) não segue links simbólicos, (f) força, (s) simbólico
ln -nfs "$CURRENT_DIR" "$LATEST_LINK"

echo "Aplicando retenção de $RETENTION_DAYS dias..."

# -maxdepth 1: Não entra nos subdiretórios
# -type d: Procura apenas diretórios
# # -mtime +$RETENTION_DAYS: Modificados há mais de $RETENTION_DAYS dias
# -exec ...: Executa 'rm -rf' neles

find "$BACKUP_ROOT" -maxdepth 1 -type d -mtime +"$RETENTION_DAYS" -name "20*" -exec rm -rf {} +

echo "Limpeza concluída."
exit 0
