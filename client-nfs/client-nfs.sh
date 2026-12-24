#!/bin/bash
set -euo pipefail

# Comprova errors
set -euo pipefail
SHARED_SERVER_DIRECTORY="/srv/shared" 
SHARED_LOCAL_DIRECTORY="/mnt/shared"
EXCHANGE_SERVER_DIRECTORY="/srv/exchange"
EXCHANGE_LOCAL_DIRECTORY="/mnt/exchange"
ADDRESS="192.168.1.1"

instal_nfs_client() {
  echo "Actualitza i instal·la el client NFS"
  sudo apt update && sudo apt install -y nfs-common
}
crea_shared_directory(){
echo "Crea el directori "$SHARED_LOCAL_DIRECTORY"
sudo mkdir -p "$SHARED_LOCAL_DIRECTORY"
echo "Canvia el propietari del directori $SHARED_LOCAL_DIRECTORY"
sudo chown nobody:nogroup "$SHARED_LOCAL_DIRECTORY
echo "Monta el directori $SHARED_LOCAL_DIRECTORY"
sudo mount -v -t nfs4 -o ro,vers=4.2,proto=tcp,timeo=30,retrans=2 $ADDRESS:$SHARED_SERVER_DIRECTORY $SHARED_LOCAL_DIRECTORY
ls -l "$SHARED_LOCAL_DIRECTORY" | less
}

crea_exchange_directory(){
echo "Crea el directori "$EXCHANGE_LOCAL_DIRECTORY"
sudo mkdir -p "$EXCHANGE_LOCAL_DIRECTORY"
echo "Canvia el propietari del directori"
sudo chown nobody:nogroup "$EXCHANGE_SERVER_DIRECTORY
echo "Monta el directori"
sudo mount -v -t nfs4 -o rw,vers=4.2,proto=tcp,timeo=30,retrans=2 $ADDRESS:$EXCHANGE_SERVER_DIRECTORY $EXCHANGE_LOCAL_DIRECTORY
ls -l "$EXCHANGE_LOCAL_DIRECTORY" | less
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../common/menu.sh"

declare -a MENU_ITEMS=(
    "instal_nfs_client:Vols instal·lar un client NFS amb /srv/shared muntat a /home/shared?"
    "crea_shared_directory:Vols crear $SHARED_SERVER_DIRECTORY com $SHARED_LOCAL_DIRECTORY ?"
     "crea_exchange_directory:Vols crear $EXCHANGE_SERVER_DIRECTORY com $EXCHANGE_LOCAL_DIRECTORY ?"
    "surt:Vols sortir?"
)

mostra_menu
read -ra opcio
executa_seleccio "${opcio[@]}"
