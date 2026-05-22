# Azure Deployment

Esta carpeta contiene los archivos para desplegar Biblioteca U en una Azure Virtual Machine con Docker Compose.

## Archivos

- `deploy-azure-vm.ps1`: crea/reutiliza la VM, abre puertos, sube el proyecto y ejecuta Docker Compose.
- `cloud-init-docker.yml`: instala Docker Engine y Docker Compose Plugin en Ubuntu.

## Servicios publicados

- Frontend: `http://PUBLIC_IP:4173`
- Catalog API: `http://PUBLIC_IP:3002`
- Chatbot API: `http://PUBLIC_IP:3003`
- Identity API / Swagger: `http://PUBLIC_IP:5132/swagger`
- RabbitMQ Management: `http://PUBLIC_IP:15672`

PostgreSQL, RabbitMQ AMQP y Redis corren dentro de la red Docker. Redis Streams se usa para eventos del chatbot y no necesita exponerse publicamente.

## Requisitos

```powershell
az login
az account show --output table
```

Configura `.env` en la raiz del proyecto con tus claves:

```env
HF_API_TOKEN=...
CHATBOT_PROVIDER=gemini
GEMINI_API_KEY=...
GROQ_API_KEY=...
OPENROUTER_API_KEY=...
```

## Despliegue basico

Desde la raiz del proyecto:

```powershell
.\azure\deploy-azure-vm.ps1 `
  -ResourceGroup "rg-biblioteca-demo" `
  -Location "centralus" `
  -VmName "vm-biblioteca-demo" `
  -VmSize "Standard_B2s"
```

## Despliegue pasando claves por parametro

```powershell
.\azure\deploy-azure-vm.ps1 `
  -ResourceGroup "rg-biblioteca-demo" `
  -Location "centralus" `
  -VmName "vm-biblioteca-demo" `
  -VmSize "Standard_B2s" `
  -HfApiToken "hf_xxx" `
  -ChatbotProvider "gemini" `
  -GeminiApiKey "gemini_xxx" `
  -GroqApiKey "groq_xxx" `
  -OpenRouterApiKey "openrouter_xxx"
```

## Verificacion en la VM

```powershell
ssh azureuser@PUBLIC_IP
```

```bash
cd ~/biblioteca-app
sudo docker compose ps
sudo docker compose logs --tail=80 chatbot-service
sudo docker compose exec -T redis redis-cli XLEN chatbot_events
```

## Checklist de presentacion

1. Abrir `http://PUBLIC_IP:4173`.
2. Iniciar sesion con `admin` / `admin`.
3. Abrir el chatbot flotante.
4. Preguntar por libros disponibles.
5. Mostrar proveedor/modelo en la respuesta.
6. Mostrar Redis Streams con `XLEN chatbot_events`.
7. Mostrar RabbitMQ Management para eventos del catalogo.

## Costos

Redis Streams es gratuito como software open-source dentro del contenedor Redis. Azure VM, disco, IP publica y trafico pueden consumir creditos o generar cargos segun la suscripcion.
