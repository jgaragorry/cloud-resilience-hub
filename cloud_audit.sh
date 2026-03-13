#!/bin/bash

# ==============================================================================
# Script: cloud_audit.sh
# Descripción: Auditoría forense de recursos activos y costos proyectados.
# Objetivo: Evitar sorpresas en la factura y mantener higiene en la nube.
# ==============================================================================

# Colores para la terminal
GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}🕵️  Iniciando Auditoría Forense en AWS...${NC}"
echo "--------------------------------------------------------"

# 1. Auditoría de Costos (FinOps)
echo -e "${GREEN}[1/3] RESUMEN DE COSTOS (Mes Actual)${NC}"
COST_DATA=$(aws ce get-cost-and-usage \
    --time-period Start=$(date +%Y-%m-01),End=$(date -d "+1 day" +%Y-%m-%d) \
    --granularity MONTHLY \
    --metrics "UnblendedCost" 2>/dev/null)

if [ $? -eq 0 ]; then
    AMOUNT=$(echo $COST_DATA | jq -r '.ResultsByTime[0].Total.UnblendedCost.Amount')
    UNIT=$(echo $COST_DATA | jq -r '.ResultsByTime[0].Total.UnblendedCost.Unit')
    echo -e "Gasto acumulado hasta hoy: ${RED}$AMOUNT $UNIT${NC}"
else
    echo "⚠️  Nota: El explorador de costos puede tardar 24h en activarse en cuentas nuevas."
fi

# 2. Auditoría de Cómputo (SRE)
echo -e "\n${GREEN}[2/3] RECURSOS DE CÓMPUTO ACTIVOS${NC}"
# Instancias EC2
INSTANCES=$(aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType]' --output table)
if [[ $INSTANCES == "" ]]; then
    echo "✅ No hay instancias EC2 encendidas."
else
    echo "$INSTANCES"
fi

# 3. Auditoría de Terraform (Estado Local)
echo -e "\n${GREEN}[3/3] RECURSOS GESTIONADOS POR TERRAFORM${NC}"
find . -name "terraform.tfstate" | while read f; do
    echo -e "Archivo de estado encontrado en: $f"
    grep -Po '"type": "\K[^"]*' "$f" | sed 's/^/  - /'
done

echo "--------------------------------------------------------"
echo -e "${CYAN}✅ Auditoría finalizada.${NC}"
