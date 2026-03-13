#!/bin/bash

# ==============================================================================
# Script: setup_env.sh
# Descripción: Automatiza la instalación de Terraform y AWS CLI en Ubuntu/WSL2.
# Idempotencia: Verifica si los paquetes ya existen antes de intentar instalar.
# ==============================================================================

set -e # Detener el script si ocurre un error

echo "🚀 Iniciando pre-configuración del entorno de ingeniería..."

# 1. Actualizar índices de paquetes
sudo apt-get update -y

# 2. Instalar dependencias base
sudo apt-get install -y gnupg software-properties-common wget curl unzip

# 3. Instalación de Terraform (Idempotente)
if ! command -v terraform &> /dev/null; then
    echo "📦 Instalando Terraform..."
    wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
    sudo apt-get update -y
    sudo apt-get install -y terraform
else
    echo "✅ Terraform ya está instalado: $(terraform -version | head -n 1)"
fi

# 4. Instalación de AWS CLI (Idempotente)
if ! command -v aws &> /dev/null; then
    echo "📦 Instalando AWS CLI..."
    sudo apt-get install -y awscli
else
    echo "✅ AWS CLI ya está instalado: $(aws --version)"
fi

echo "--------------------------------------------------------"
echo "🎉 ¡Configuración completada con éxito!"
echo "Próximo paso manual: Ejecuta 'aws configure' para tus credenciales."
echo "--------------------------------------------------------"
