# Guia paso a paso para desplegar Biblioteca U en Azure

Esta guia despliega la aplicacion completa en una Azure Virtual Machine usando Docker Compose.

## Arquitectura desplegada

- Frontend React/Nginx: `4173`
- Identity API .NET: `5132`
- Catalog API Node.js: `3002`
- Chatbot API Node.js: `3003`
- PostgreSQL: `5432` interno al stack
- RabbitMQ Management: `15672`
- Redis Streams: `6379` interno al stack
- APIs externas: Hugging Face, Gemini, Groq y OpenRouter

## 1. Requisitos

Instala y ten disponible:

- Docker Desktop para probar localmente.
- Azure CLI.
- SSH y SCP en PowerShell.
- Una suscripcion Azure con permisos para crear VM, red y reglas NSG.
- Claves reales de IA para los proveedores que quieras demostrar.

Inicia sesion en Azure:

```powershell
az login
az account show --output table
```

## 2. Configurar variables locales

Copia la plantilla:

```powershell
Copy-Item .env.example .env
```

Edita `.env`:

```env
HF_API_TOKEN=tu_token_huggingface
CHATBOT_PROVIDER=gemini
GEMINI_API_KEY=tu_key_gemini
GEMINI_MODEL=gemini-2.5-flash
GROQ_API_KEY=tu_key_groq
GROQ_MODEL=llama-3.1-8b-instant
OPENROUTER_API_KEY=tu_key_openrouter
OPENROUTER_MODEL=mistralai/mistral-7b-instruct:free
```

No subas `.env` a Git. El proyecto incluye `.env.example` para documentar las variables sin exponer secretos.

## 3. Probar local antes de subir

Desde la raiz del proyecto:

```powershell
docker compose --env-file .env up -d --build
docker compose ps
```

Abre:

- Frontend: `http://localhost:4173`
- Swagger: `http://localhost:5132/swagger`
- Catalog health: `http://localhost:3002/api/catalog/health`
- Chatbot health: `http://localhost:3003/api/chatbot/health`
- RabbitMQ: `http://localhost:15672` con `guest` / `guest`

Valida Redis Streams:

```powershell
docker compose exec -T redis redis-cli PING
docker compose exec -T redis redis-cli XLEN chatbot_events
```

## 4. Desplegar en Azure

El proyecto incluye:

```powershell
.\azure\deploy-azure-vm.ps1
```

Comando recomendado:

```powershell
.\azure\deploy-azure-vm.ps1 `
  -ResourceGroup "rg-biblioteca-demo-centralus" `
  -Location "centralus" `
  -VmName "vm-biblioteca-demo" `
  -VmSize "Standard_B2s"
```

El script lee las claves desde:

1. Parametros del script.
2. Variables de entorno de PowerShell.
3. Archivo `.env`.

Tambien puedes pasarlas por parametro:

```powershell
.\azure\deploy-azure-vm.ps1 `
  -ResourceGroup "rg-biblioteca-demo-centralus" `
  -Location "centralus" `
  -VmName "vm-biblioteca-demo" `
  -VmSize "Standard_B2s" `
  -HfApiToken "hf_xxx" `
  -ChatbotProvider "gemini" `
  -GeminiApiKey "gemini_xxx" `
  -GroqApiKey "groq_xxx" `
  -OpenRouterApiKey "openrouter_xxx"
```

## 5. Que hace el script

1. Valida Azure CLI.
2. Lee claves IA y modelos.
3. Crea o reutiliza el Resource Group.
4. Crea o reutiliza una VM Ubuntu.
5. Instala Docker con `cloud-init`.
6. Abre puertos publicos: `4173`, `3002`, `3003`, `5132`, `15672`.
7. Genera `.env` para Azure con la IP publica.
8. Empaqueta el proyecto sin `.env` local ni `node_modules`.
9. Copia el proyecto a `~/biblioteca-app`.
10. Ejecuta `sudo docker compose --env-file .env up -d --build`.

## 6. URLs esperadas

Al finalizar, el script imprime:

```text
Frontend: http://PUBLIC_IP:4173
Catalog API health: http://PUBLIC_IP:3002/api/catalog/health
Chatbot API health: http://PUBLIC_IP:3003/api/chatbot/health
Identity API: http://PUBLIC_IP:5132/swagger
RabbitMQ Management: http://PUBLIC_IP:15672
```

## 7. Verificar contenedores en la VM

Conecta por SSH:

```powershell
ssh azureuser@PUBLIC_IP
```

En la VM:

```bash
cd ~/biblioteca-app
sudo docker compose ps
sudo docker compose logs --tail=80 chatbot-service
sudo docker compose exec -T redis redis-cli XLEN chatbot_events
```

Logs esperados del chatbot:

```text
[Redis Streams] Connected to chatbot_events.
[Redis Streams] Logger consumer active on "chatbot_events".
Chatbot Service running on port 3003
Redis Streams: connected
```

## 8. Demostracion funcional

1. Abre `http://PUBLIC_IP:4173`.
2. Inicia sesion con `admin` / `admin`.
3. Abre el boton flotante del chatbot.
4. Pregunta:

   ```text
   Recomiendame un libro disponible sobre arquitectura de software.
   ```

5. Confirma que el widget muestra una respuesta IA y el proveedor/modelo.
6. En la VM revisa eventos:

   ```bash
   sudo docker compose logs --tail=120 chatbot-service
   sudo docker compose exec -T redis redis-cli XLEN chatbot_events
   ```

## 9. Problemas comunes

### Azure bloquea la region

Si aparece `RequestDisallowedByAzure`, usa una region permitida por tu suscripcion:

```powershell
az policy assignment list --query "[].parameters" --output json
```

### No hay capacidad para la VM

Si aparece `SkuNotAvailable`, cambia region o tamano:

```powershell
.\azure\deploy-azure-vm.ps1 -Location "centralus" -VmSize "Standard_B2s"
```

### El chatbot usa fallback local

Revisa:

- Que al menos una clave exista: `GEMINI_API_KEY`, `GROQ_API_KEY` u `OPENROUTER_API_KEY`.
- Que `CHATBOT_PROVIDER` coincida con una clave configurada.
- Que la VM tenga salida a internet hacia las APIs externas.

Reinicia:

```bash
cd ~/biblioteca-app
sudo docker compose --env-file .env up -d --build chatbot-service
```

### Redis no muestra eventos

Verifica que Redis este sano:

```bash
sudo docker compose ps redis
sudo docker compose logs --tail=80 redis
sudo docker compose exec -T redis redis-cli XINFO STREAM chatbot_events
```

## 10. Nota de costos

Redis Streams es gratuito porque se ejecuta como contenedor open-source. La VM, IP publica, disco y trafico en Azure pueden generar costo si la suscripcion no tiene creditos activos.


## 11. Actualización de Cambios en Azure (Proyecto Desplegado)

Si el proyecto **ya está desplegado en la VM de Azure** (`172.202.25.203`) y necesitas actualizar cambios:

### Opción A: Actualización Rápida (Cambios de Código)

**Usar esta opción si solo cambiaste código en:**
- `biblioteca-microservicios/catalog-service`
- `biblioteca-microservicios/mini-identity-api-dotnet-main`
- `Biblioteca-Frontend`
- `.env` (variables de configuración)

#### Paso 1: Conectar a la VM
```powershell
ssh azureuser@172.202.25.203
```

#### Paso 2: Actualizar código (opción con Git)
```powershell
# En la VM, si el proyecto está versionado con Git
cd ~/biblioteca-app
git pull origin main
```

#### Paso 3: Actualizar código (opción sin Git - recomendado)
```powershell
# Desde tu máquina local (PowerShell)
# Copiar cambios del catalog-service
scp -r "c:\Users\AlexP\OneDrive\Escritorio\Teleco 1\biblioteca-microservicios\catalog-service" `
  "azureuser@172.202.25.203:~/biblioteca-app/biblioteca-microservicios/"

# Copiar cambios del identity-service
scp -r "c:\Users\AlexP\OneDrive\Escritorio\Teleco 1\biblioteca-microservicios\mini-identity-api-dotnet-main" `
  "azureuser@172.202.25.203:~/biblioteca-app/biblioteca-microservicios/"

# Copiar cambios del frontend
scp -r "c:\Users\AlexP\OneDrive\Escritorio\Teleco 1\Biblioteca-Frontend" `
  "azureuser@172.202.25.203:~/biblioteca-app/"

# Copiar .env actualizado (si hay nuevas variables)
scp "c:\Users\AlexP\OneDrive\Escritorio\Teleco 1\.env" `
  "azureuser@172.202.25.203:~/biblioteca-app/.env"
```

#### Paso 4: Reconstruir contenedores
```powershell
# Conectar a VM
ssh azureuser@172.202.25.203

# En la VM:
cd ~/biblioteca-app
sudo docker compose up -d --build

# Verificar que todo esté corriendo
sudo docker compose ps
```

#### Paso 5: Verificar servicios
```powershell
# Desde tu máquina local:
curl http://172.202.25.203:4173                    # Frontend
curl http://172.202.25.203:3002/api/catalog/health # Catalog
curl http://172.202.25.203:3003/api/chatbot/health # Chatbot
curl http://172.202.25.203:5132/swagger            # Identity
```

**⏱️ Tiempo estimado**: 5-10 minutos

---

### Opción B: Redeployment Completo (Cambios de Infraestructura)

**Usar esta opción si cambiaste:**
- `docker-compose.yml`
- `Dockerfile` de cualquier servicio
- Configuración de Azure
- Variables críticas en `.env`

#### Paso 1: Ejecutar script de despliegue desde local
```powershell
cd "c:\Users\AlexP\OneDrive\Escritorio\Teleco 1"


#### Paso 2: Esperar a que se complete
- Script verificará cambios
- Creará nueva imagen Docker con `--build`
- Posible que cambie la IP pública
- Todo listo en 10-15 minutos

#### Paso 3: Verificar nueva IP
```powershell
# El script imprimirá la nueva IP al final
# Nota la URL:
# Frontend: http://NEW_IP:4173
```

**⏱️ Tiempo estimado**: 10-15 minutos

---

### Comparativa: ¿Cuándo usar cada opción?

| Escenario | Opción | Razón |
|-----------|--------|-------|
| Cambié solo `.js` o `.jsx` | A (Rápida) | Solo rebuild de contenedores |
| Cambié `.env` variables | A (Rápida) | Puedo copiar solo `.env` |
| Cambié `Dockerfile` | B (Completo) | Necesita reconstrucción total |
| Cambié `docker-compose.yml` | B (Completo) | Afecta orquestación |
| Agregué nueva variable en .env | A (Rápida) | Solo actualizar archivo |
| Cambié múltiples servicios | A (Rápida) | SCP es suficiente |
| Cambié Azure config/ports | B (Completo) | Afecta infraestructura |

---

### Troubleshooting - Problemas Comunes

#### **Problema: Cambios no se ven después de actualizar**

```powershell
# Solución 1: Forzar rebuild sin caché
ssh azureuser@172.202.25.203
cd ~/biblioteca-app
sudo docker compose down
sudo docker system prune -a -f
sudo docker compose up -d --build
```

#### **Problema: Permiso denegado en SCP**

```powershell
# Verificar que azureuser@172.202.25.203 sea accesible
# Si no funciona, asegúrate que tu clave SSH está autorizada
# El script de despliegue genera claves automáticamente
```

#### **Problema: Servicios no conectan a la BD después de actualizar**

```powershell
# Verificar que PostgreSQL sigue corriendo
ssh azureuser@172.202.25.203
sudo docker compose logs postgres

# Si está corrupta, resetear:
sudo docker compose down -v  # -v elimina volúmenes
sudo docker compose up -d --build
```

#### **Problema: Redis o RabbitMQ perdieron datos**

```powershell
# Normal después de docker compose down
# Los datos se pierden si no usaste volúmenes persistentes
# Para preservar: agregar volúmenes en docker-compose.yml

redis:
  volumes:
    - redis_data:/data

volumes:
  redis_data:
```

---

### Checklist Post-Actualización

Después de cualquier actualización, verifica:

- ✅ Frontend abre en navegador
- ✅ Login funciona (usuario: admin, password: admin)
- ✅ Catálogo muestra libros
- ✅ Recomendador IA responde
- ✅ Chatbot widget abre y responde
- ✅ Redis Streams registra eventos: `docker compose exec -T redis redis-cli XLEN chatbot_events`
- ✅ RabbitMQ Management: `http://172.202.25.203:15672` (guest/guest)
- ✅ Swagger Identity: `http://172.202.25.203:5132/swagger`

```powershell
# Script de verificación rápida
$IP = "172.202.25.203"

Write-Host "Verificando servicios..."
Invoke-WebRequest "http://${IP}:4173" | Select-Object StatusCode
Invoke-WebRequest "http://${IP}:3002/api/catalog/health" | Select-Object StatusCode
Invoke-WebRequest "http://${IP}:3003/api/chatbot/health" | Select-Object StatusCode
Invoke-WebRequest "http://${IP}:5132/swagger" | Select-Object StatusCode

Write-Host "✅ Todos los servicios están activos"
```

---