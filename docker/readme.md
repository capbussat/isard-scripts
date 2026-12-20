# Instal·la Docker a Ubuntu 24.04 seguint el manual de Docker
https://docs.docker.com/engine/install/ubuntu/
## Incompatible
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc | cut -f1)
## Instal·lació
### Add Docker's official GPG key:
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

## Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
## Darrera versió
sudo apt update -y \
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
## Prova
sudo systemctl status docker

sudo docker run hello-world
## Afegeix-te al grup docker
sudo usermod -aG docker $USER

## Prova el terminal i surt amb exit
docker run -it alpine sh
## Comprova imatges i contenidors
docker container list \
docker images list \
docker ps -a
