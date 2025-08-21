# Configuración del Servidor - PEPAdb

## Introducción

Esta guía describe la configuración básica del servidor para PEPAdb.

## Requisitos del Sistema

### Especificaciones Mínimas

- **CPU**: 2 cores
- **RAM**: 4GB
- **Almacenamiento**: 20GB SSD
- **Red**: 100 Mbps

### Sistema Operativo

- **Ubuntu**: 20.04 LTS o superior
- **Debian**: 11 o superior

## Configuración del Sistema Operativo

### 1. Actualización del Sistema

```bash
# Actualizar paquetes del sistema
sudo apt update && sudo apt upgrade -y

# Instalar paquetes esenciales
sudo apt install -y curl wget git unzip htop ufw
```

### 2. Configuración de Firewall

```bash
# Configurar UFW
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Permitir SSH
sudo ufw allow ssh

# Permitir puertos de PEPAdb
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 5433/tcp
sudo ufw allow 8080/tcp

# Habilitar firewall
sudo ufw enable
```

### 3. Configuración de Zona Horaria

```bash
# Configurar zona horaria
sudo timedatectl set-timezone Europe/Madrid

# Verificar configuración
timedatectl status
```

## Instalación de Docker

### 1. Instalar Docker Engine

```bash
# Eliminar versiones anteriores
sudo apt remove docker docker-engine docker.io containerd runc

# Instalar dependencias
sudo apt install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Añadir clave GPG oficial
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Configurar repositorio
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Instalar Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io
```

### 2. Instalar Docker Compose

```bash
# Instalar Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Verificar instalación
docker --version
docker compose version
```

### 3. Configurar Docker

```bash
# Añadir usuario al grupo docker
sudo usermod -aG docker $USER

# Reiniciar Docker
sudo systemctl restart docker
sudo systemctl enable docker
```

## Configuración de Red

### 1. Verificar Puertos

```bash
# Verificar puertos en uso
sudo netstat -tulpn | grep -E ':(80|443|5433|8080)'

# Verificar puertos abiertos
sudo ufw status numbered
```

## Configuración de Almacenamiento

### 1. Verificar Espacio Disponible

```bash
# Verificar espacio en disco
df -h

# Verificar espacio en memoria
free -h
```

## Verificación de la Configuración

### 1. Verificar Servicios del Sistema

```bash
# Verificar servicios críticos
sudo systemctl status docker
sudo systemctl status ufw
```

### 2. Verificar Configuración de Red

```bash
# Verificar firewall
sudo ufw status verbose

# Verificar puertos abiertos
sudo netstat -tulpn | grep -E ':(80|443|5433|8080)'
```

### 3. Verificar Recursos del Sistema

```bash
# Verificar recursos disponibles
free -h
df -h
nproc
```

## Mantenimiento del Servidor

### 1. Tareas de Mantenimiento Diario

```bash
# Actualizar paquetes del sistema
sudo apt update && sudo apt upgrade -y

# Limpiar imágenes Docker no utilizadas
docker image prune -f
```

### 2. Tareas de Mantenimiento Semanal

```bash
# Verificar espacio en disco
df -h

# Verificar estado de los contenedores
docker compose ps
```

## Contacto y Soporte

### Para Problemas de Configuración del Servidor

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Configuración Servidor PEPAdb"

### Para Consultas Técnicas

- **Email**: codriozola@us.es
- **Asunto**: "Consulta Técnica Servidor PEPAdb"

---

**Nota**: Esta configuración está optimizada para el entorno de producción de PEPAdb.
