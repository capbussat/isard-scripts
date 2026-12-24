#!/bin/bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ADDR="192.168.1.1/24"
NET="192.168.1.0/24"
SHARED=/srv/shared
EXCHANGE=/srv/exchange

clear
echo "Fitxer d'instal·lació:"
echo "***";
instala_nfs(){
  sudo apt update -y && sudo apt upgrade -y
  sudo apt install nfs-kernel-server -y
  echo "Instal·lació completa"
  sudo systemctl restart nfs-kernel-server
  sudo systemctl status nfs-kernel-server
  echo "***";
}

crea_fitxer_exports(){
  sudo mkdir -p ${SHARED}
  echo "Creat el directori ${SHARED} per només lectura"
  sudo chown -R nobody:nogroup ${SHARED}
  sudo find ${SHARED} -type d -exec chmod 755 {} +
  sudo find ${SHARED} -type f -exec chmod 644 {} +
  echo "Permisos aplicats."
  sudo mkdir -p ${EXCHANGE}
  echo "Creat el directori ${EXCHANGE} per lectura/escriptura"
  sudo chown -R nobody:nogroup ${EXCHANGE}
  sudo chmod 2775 "${EXCHANGE}"
  sudo find "${EXCHANGE}" -type d -exec chmod 2775 {} +
  sudo find "${EXCHANGE}" -type f -exec chmod 664 {} +  
  echo "Permisos aplicats."

  if [ -f /etc/exports ]; then
    echo "Ja existeix /etc/exports. Pulsa qualsevol tecla per esborrar-lo o surt amb cltr+c)?"
    read -n1 tecla;
    sudo rm /etc/exports
    echo "Esborrat /etc/exports ..."
  fi
  sudo touch /etc/exports
  echo "${SHARED} ${NET}(ro,sync,all_squash,no_subtree_check)" | sudo tee -a /etc/exports   
  echo "${EXCHANGE} ${NET}(rw,sync,all_squash,no_subtree_check)"  | sudo tee -a /etc/exports   
  sudo exportfs -rav
  echo "Permís de lectura per a la xarxa ${NET}."
}

install_autofs(){
  sudo apt update -y &&  sudo apt install autofs nfs-common -y
  sudo touch /etc/auto.master
  sudo touch /etc/auto.nfs
  echo "en desenvolupament" | sudo tee -a /etc/auto.master
  echo "Creat /etc/auto.master"
  
}

actualitza_xarxa(){
if [ -f "/etc/netplan/99-isardvdi-conf.yaml" ]; then 
    echo "Fent backup"
    sudo mv /etc/netplan/99-isardvdi-conf.yaml /etc/netplan/99-isardvdi-conf.yaml.bak
fi

if [ ! -f "/etc/netplan/99-isardvdi-conf2.yaml" ]; then 
    echo "Crea el nou fitxer a netplan."
    cat > "/etc/netplan/99-isardvdi-conf2.yaml" <<EOF
network:
  version: 2
  ethernets:
    enp1s0: 
      dhcp4: true
      dhcp6: false
    enp2s0:
      dhcp4: false
      dhcp6: false
      addresses:
        - ${ADDR}
EOF
    sudo chmod 600 /etc/netplan/99-isardvdi-conf2.yaml
    sudo netplan apply
else
    echo "No cal actualitzar la configuració de netplan"
fi
}

comprova_xarxa(){
  echo 
  ip address show
  echo 
  ip route show
}

surt(){
echo "Adéu";
}

desactiva_nfs3(){
  echo "Desactiva nfs3: "
  echo "Afegeix vers3=n sota de [nfsd] i reinicia el servidor"
  echo "sudo systemctl restart nfs-kernel-server"
}

MENU_FILE="$SCRIPT_DIR/../common/menu.sh"
if [ ! -f "${MENU_FILE}" ]; then
  echo "Error: no s'ha trobat ${MENU_FILE}" >&2
  exit 1
fi
source "${MENU_FILE}"

declare -a MENU_ITEMS=(
  "instala_nfs:Vols instal·lar el servidor NFS?"
  "crea_fitxer_exports: Vols afegir ${SHARED} en lectura i ${EXCHANGE} de lectura/escriptura a /etc/exports?"
  "desactiva_nfs3:Vols desactivar nfs3?"
  "actualitza_xarxa:Vols actualitzar la xarxa, mantenint enp1s0 amb dhcp i enp2s0 192.168.1.1/24?"
  "comprova_xarxa:Vols comprovar la xarxa?"
  "surt:Vols sortir?"
)

mostra_menu
read -ra opcio
executa_seleccio "${opcio[@]}"
echo
echo "Executat sense errors."
