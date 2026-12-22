#!/bin/bash
#!/bin/bash
set -euo pipefail

# Comprova errors
set -euo pipefail
SERVER_DIRECTORY="/srv/samba" 

instal_samba(){
echo "Instal·la Samba server"
sudo apt update && sudo apt install samba
sudo systemctl enable --now smbd
echo "Crea el directori"
sudo mkdir -p "$SERVER_DIRECTORY"
sudo chown -R nobody:nogroup "$SERVER_DIRECTORY"
sudo find "$SERVER_DIRECTORY" -type d -exec chmod 755 {} +
sudo find "$SERVER_DIRECTORY" -type f -exec chmod 644 {} +
echo "Configura el servidor"
if [ -f /etc/samba/smb.conf ]; then
cat << 'EOF' | sudo tee -a /etc/samba/smb.conf
[share]
path = /srv/samba
read only = no
browseable = yes
guest ok = no
valid users = smbuser
EOF
fi
echo "Comprovacions: "
sudo systemctl restart smbd
sudo systemctl status smbd
}

add_samba_user(){
echo "Crea un usuari i afegeix-lo a samba"
sudo useradd -s /usr/sbin/nologin smbuser
sudo smbpasswd -a smbuser
sudo chown -R smbuser:smbuser "$SERVER_DIRECTORY"
sudo chmod -R 770 "$SERVER_DIRECTORY"
sudo testparm -s
sudo systemctl restart smbd
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../common/menu.sh"

declare -a MENU_ITEMS=(
    "instal_samba:Vols instal·lar un servidor Samba /srv/samba?"
    "add_samba_user:Vols afegir un usuari smbuser?
    "surt:Vols sortir?"
)

mostra_menu
read -ra opcio
executa_seleccio "${opcio[@]}"
