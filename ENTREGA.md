# Entrega: Biblioteca U - Aplicación Completa con Microservicios, IA y Despliegue en Azure

Este documento resume la entrega completa de la aplicación Biblioteca U, un sistema integral de gestión de biblioteca universitaria con múltiples servicios de IA, arquitectura de microservicios, mensajería asincrónica y despliegue en la nube.

## 1. Descripción General del Proyecto

**Biblioteca U** es una plataforma web moderna que ofrece:

- **Autenticación y control de acceso** basado en roles (RBAC)
- **Catálogo de libros** con búsqueda avanzada y recomendaciones inteligentes
- **Asistente conversacional IA** para consultas naturales del usuario
- **Integración con múltiples proveedores de IA** (Hugging Face, Gemini, Groq, OpenRouter)
- **Mensajería asincrónica** con soporte dual para RabbitMQ y Azure Service Bus
- **Event streaming** con Redis Streams para análisis en tiempo real
- **Arquitectura de microservicios** completamente dockerizada
- **Despliegue automático en Azure** con infraestructura como código

## 2. Problemas Resueltos

El proyecto aborda varios desafíos de desarrollo moderno:

- **Autenticación distribuida**: Servicio centralizado de identidad (.NET) que autentica múltiples frontends
- **Recomendaciones inteligentes**: Clasificación de libros usando Hugging Face Inference API
- **Asistencia conversacional**: Chatbot con fallback inteligente entre múltiples proveedores de IA
- **Comunicación asincrónica**: Evento streaming para desacoplar servicios sin aumentar costos
- **Escalabilidad**: Microservicios independientes que pueden escalar por separado
- **Reproducibilidad**: Infraestructura completa definida en código, deployable en minutos
- **Demostrabilidad**: Acceso públicamente disponible en Azure durante la presentación

## 3. Arquitectura General de Solución

La solución implementa una arquitectura de **microservicios desacoplada** con los siguientes componentes:

### **Frontend (React + Vite)**
- Aplicación SPA modern con React 18 y Tailwind CSS
- Autenticación con JWT almacenado en localStorage
- Páginas: Login, Registro, Catálogo, Panel Administrativo
- Widget flotante de chatbot integrado
- Consumo de tres servicios backend independientes

### **Identity Service (.NET 10.0)**
- API de autenticación y autorización
- Gestión de roles y permisos (RBAC)
- Base de datos PostgreSQL con esquema de usuarios
- Endpoints: `/auth/login`, `/auth/register`, `/auth/me`
- Swagger UI para testing

### **Catalog Service (Node.js)**
- API de gestión de libros
- Búsqueda avanzada y filtrado
- Recomendador IA con Hugging Face Inference API
- Clasificación MNLI (Multi-Class Natural Language Inference)
- Parseo inteligente de respuestas con fallback local
- Integración con RabbitMQ para eventos

### **Chatbot Service (Node.js)**
- Microservicio de asistencia conversacional
- Soporte para múltiples proveedores de IA con fallback automático
- Validación JWT contra Identity Service
- Contexto dinámico del catálogo
- Event streaming con Redis Streams
- Respuestas locales controladas cuando todos los proveedores fallan

### **Capas de Datos y Mensajería**
- **PostgreSQL 16**: Persistencia de usuarios, roles, libros
- **Redis Streams**: Event streaming asincrónico para chatbot
- **RabbitMQ**: Message broker para eventos del catálogo (extensible a Azure Service Bus)

## 4. MVP Funcional Completo

La aplicación implementa un MVP completo con todas las características solicitadas:

### **Autenticación y Autorización**
- ✅ Sistema de login con JWT
- ✅ Registro de nuevos usuarios
- ✅ RBAC (Admin, User)
- ✅ Protección de rutas en frontend
- ✅ Validación de tokens en backend

### **Catálogo de Libros**
- ✅ Listado paginado de libros
- ✅ Búsqueda por título, autor, categoría
- ✅ Filtros avanzados
- ✅ Recomendador IA con Hugging Face
- ✅ Clasificación inteligente de relevancia

### **Servicios de IA Integrados**
- ✅ **Hugging Face Inference API** - Clasificación de libros (MNLI)
- ✅ **Google Gemini** - Explicaciones conversacionales de recomendaciones
- ✅ **Groq Cloud** - Alternativa para chat conversacional
- ✅ **OpenRouter** - Modelos abiertos gratuitos como fallback
- ✅ Fallback automático si un proveedor falla

### **Chatbot Conversacional**
- ✅ Widget flotante en interfaz
- ✅ Preguntas en lenguaje natural
- ✅ Contexto de catálogo en respuestas
- ✅ Soporte multiusuario con JWT
- ✅ Respuestas locales como último fallback

### **Mensajería Asincrónica**
- ✅ RabbitMQ para eventos del catálogo
- ✅ Redis Streams para eventos del chatbot
- ✅ Soporte opcional para Azure Service Bus
- ✅ Event streaming para auditoría

### **Prueba Rápida Local**

```powershell
# Levantar todo localmente
docker compose up -d --build

# Verificar Health Checks
Invoke-RestMethod http://localhost:4173       # Frontend
Invoke-RestMethod http://localhost:5132/swagger # Identity
Invoke-RestMethod http://localhost:3002/api/catalog/health # Catalog
Invoke-RestMethod http://localhost:3003/api/chatbot/health  # Chatbot

# Verificar mensajería
docker compose exec -T redis redis-cli XLEN chatbot_events
docker compose exec -T rabbitmq rabbitmq-diagnostics list_channels
```

## 5. Stack Tecnológico

| Componente | Tecnología | Versión | Propósito |
|---|---|---|---|
| **Frontend** | React + Vite | 18 + Latest | SPA moderna |
| **Frontend Styling** | Tailwind CSS | Latest | Diseño responsivo |
| **Frontend Bundling** | Vite | Latest | Build optimizado |
| **Servidor Frontend** | Nginx | Alpine | Producción |
| **Backend Auth** | .NET | 10.0 | API RESTful segura |
| **Backend Catalog** | Node.js + Express | 18 LTS | API microservicio |
| **Backend Chatbot** | Node.js + Express | 20 LTS | API asincrónica |
| **Base de Datos** | PostgreSQL | 16 | OLTP relacional |
| **Cache/Streams** | Redis | 7 Alpine | Event streaming |
| **Message Broker** | RabbitMQ | 3 Management | Mensajería asincrónica |
| **Orquestación** | Docker Compose | Latest | Local + dev |
| **Cloud** | Azure | N/A | Infraestructura producción |
| **Contenedores** | Docker | Latest | Reproducibilidad |
| **IaC** | PowerShell + Az CLI | N/A | Automatización Azure |

## 6. Cumplimiento de Requerimientos

### ✅ **1. Aplicación Dockerizada**
- **Dockerfile funcional**: ✅ 3 Dockerfiles (Frontend, Catalog, Identity)
- **Ejecución exitosa**: ✅ Todos los contenedores corren correctamente
- **Docker Compose**: ✅ Orquestación completa de 7 servicios
- **Arquitectura de microservicios**: ✅ Frontend/Backend/Auth separados
- **Servicios desacoplados**: ✅ Comunicación vía HTTP/WebSocket

### ✅ **2. Despliegue en Azure**
- **Azure Kubernetes Service**: Despliegue AKS funcional en `http://52.158.169.2`
- **ACR**: Imagenes publicadas en `acrbiblioalex25.azurecr.io`
- **Azure VM**: ✅ Automatizado con PowerShell
- **Acceso público VM**: ✅ IP: `172.202.25.203`
- **Stack ejecutable**: ✅ Docker Compose en la VM
- **Puertos abiertos**: ✅ 4173, 5132, 3002, 3003, 15672
- **Reproducibilidad**: ✅ Script `deploy-azure-vm.ps1`

### ✅ **3. Integración de IA**
- **Hugging Face API**: ✅ Clasificación de libros (BART-Large-MNLI)
- **Google Gemini**: ✅ Explicaciones conversacionales
- **Groq Cloud**: ✅ Chat alternativo
- **OpenRouter**: ✅ Modelos abiertos gratuitos
- **Fallback robusto**: ✅ Si falla un proveedor, continúa

### ✅ **4. Mensajería Asincrónica (Bonus)**
- **RabbitMQ**: ✅ Implementado y funcionando
- **Redis Streams**: ✅ Event logging del chatbot
- **Azure Service Bus**: ✅ Soporte opcional
- **Fallback automático**: ✅ Si Azure SB falla, usa RabbitMQ

## 7. Diagrama de Infraestructura en la Nube
flowchart LR
  User["Usuario"] --> Browser["Navegador"]
  Browser --> PublicIP["IP publica Azure VM"]
  PublicIP --> Frontend["Frontend Nginx:4173"]
  PublicIP --> Identity["Identity API .NET:5132"]
  PublicIP --> Catalog["Catalog API Node:3002"]
  PublicIP --> Chatbot["Chatbot API Node:3003"]

  subgraph VM["Azure Virtual Machine Ubuntu + Docker Compose"]
    Frontend --> Identity
    Frontend --> Catalog
    Frontend --> Chatbot
    Catalog --> Postgres["PostgreSQL 16"]
    Identity --> Postgres
    Catalog --> Rabbit["RabbitMQ"]
    Chatbot --> Redis["Redis Streams"]
  end

  Catalog --> HuggingFace["Hugging Face API"]
  Chatbot --> Gemini["Gemini API"]
  Chatbot --> Groq["Groq API"]
  Chatbot --> OpenRouter["OpenRouter API"]
```

## 8. Diagrama de Arquitectura de Aplicación

```mermaid
flowchart TB
  Frontend["React + Vite + Tailwind"] --> AuthApi["auth.api.js"]
  Frontend --> CatalogApi["catalog.api.js"]
  Frontend --> ChatbotApi["chatbot.api.js"]

  AuthApi --> Identity["identity-service"]
  CatalogApi --> Catalog["catalog-service"]
  ChatbotApi --> Chatbot["chatbot-service"]

  Chatbot --> AuthMiddleware["JWT introspection"]
  AuthMiddleware --> Identity
  Chatbot --> CatalogContext["Catalog snapshot"]
  CatalogContext --> Catalog
  Chatbot --> AiRouter["AI provider fallback router"]
  AiRouter --> Gemini
  AiRouter --> Groq
  AiRouter --> OpenRouter
  Chatbot --> RedisStreams["Redis Streams event log"]
```

## 9. Diagrama de Arquitectura de Datos

```mermaid
erDiagram
  USERS ||--o{ USER_ROLES : has
  ROLES ||--o{ USER_ROLES : assigned
  ROLES ||--o{ ROLE_PERMISSIONS : grants
  PERMISSIONS ||--o{ ROLE_PERMISSIONS : contains
  BOOKS ||--o{ CATALOG_EVENTS : emits
  CHAT_MESSAGES ||--o{ CHATBOT_EVENTS : emits

  USERS {
    uuid id
    string username
    string email
    string password_hash
    string status
  }
  ROLES {
    uuid id
    string name
  }
  PERMISSIONS {
    uuid id
    string code
    string description
  }
  BOOKS {
    uuid id
    string title
    string author
    json categories
    int total_copies
    int available_copies
  }
  CHATBOT_EVENTS {
    string stream_id
    string event
    string timestamp
    json payload
  }
```

Datos persistentes:

- PostgreSQL: libros, usuarios, roles y permisos.
- Redis Streams: eventos operativos del chatbot.
- RabbitMQ: eventos existentes del catalogo.

## 10. Diagrama de Arquitectura Docker

```mermaid
flowchart LR
  subgraph Compose["docker-compose.yml"]
    Postgres["postgres:16-alpine"]
    RabbitMQ["rabbitmq:3-management-alpine"]
    Redis["redis:7-alpine"]
    Identity["identity-service .NET"]
    Catalog["catalog-service Node 18"]
    Chatbot["chatbot-service Node 20"]
    Frontend["frontend Nginx"]
  end

  Identity --> Postgres
  Catalog --> Postgres
  Catalog --> RabbitMQ
  Chatbot --> Redis
  Chatbot --> Identity
  Chatbot --> Catalog
  Frontend --> Identity
  Frontend --> Catalog
  Frontend --> Chatbot
```

Puertos:

- Frontend: `4173`
- Identity: `5132`
- Catalog: `3002`
- Chatbot: `3003`
- PostgreSQL: `5432`
- RabbitMQ: `5672`, `15672`
- Redis: `6379`

## 11. Despliegue en Azure - Diagrama de Arquitectura Infraestructura

```mermaid
flowchart TB
  Dev["Equipo local"] --> Script["azure/deploy-azure-vm.ps1"]
  Script --> AzureCLI["Azure CLI"]
  AzureCLI --> RG["Resource Group"]
  RG --> NSG["Network Security Group"]
  RG --> VM["Ubuntu VM<br/>172.202.25.203"]

  VM --> Docker["Docker Engine + Compose"]
  Docker --> Stack["Biblioteca U stack"]
  Stack --> PublicPorts["Puertos Públicos:<br/>4173, 3002, 3003, 5132, 15672"]
  Stack --> InternalPorts["Puertos Internos:<br/>5432, 5672, 6379"]
```

### Proceso de Despliegue Automatizado

El script PowerShell (`deploy-azure-vm.ps1`) ejecuta:

1. Verifica Azure CLI y autentica
2. Lee tokens de `.env` (HF_API_TOKEN, GEMINI_API_KEY, etc.)
3. Crea Resource Group en eastus2
4. Crea Ubuntu 22.04 VM
5. Abre puertos necesarios en NSG
6. Genera `.env` con URLs públicas
7. Comprime y copia proyecto vía SSH/SCP
8. Ejecuta `docker compose up -d --build` en la VM

**Nota de costos**: Redis Streams es gratuito (open-source). Azure VM consume créditos según región/tamaño.

## 12. Despliegue y Actualización en Azure - Guía Operacional

### Despliegue Inicial

Ejecutar desde PowerShell en la raíz del proyecto:

```powershell
.\azure\deploy-azure-vm.ps1 -HfApiToken "tu_token_hugging_face"
```

El script automáticamente:
- Verifica Azure CLI
- Lee tokens de `.env` (HF_API_TOKEN, GEMINI_API_KEY, etc.)
- Crea Resource Group en `eastus2`
- Crea Ubuntu 22.04 VM
- Abre puertos necesarios (4173, 3002, 3003, 5132, 15672)
- Genera `.env` con URLs públicas
- Copia proyecto vía SSH/SCP
- Ejecuta `docker compose up -d --build`

### Actualizar Cambios en VM Existente

Si la VM ya está desplegada (`172.202.25.203`), tienes dos opciones:

#### **Opción 1: Redeployment completo (garantizado)**
```powershell
.\azure\deploy-azure-vm.ps1 -HfApiToken "tu_token"
```
- ✅ Garantiza sincronización total
- ⏱️ Tarda 10-15 minutos
- 📍 Posible cambio de IP

#### **Opción 2: Update rápido (solo cambios)**
```powershell
# Copiar cambios de código
scp -r "c:\ruta\local\biblioteca-microservicios\catalog-service" `
  "azureuser@172.202.25.203:~/biblioteca-app/biblioteca-microservicios/"

# Copiar .env actualizado si cambió
scp "c:\ruta\local\.env" "azureuser@172.202.25.203:~/biblioteca-app/"

# Conectar y hacer rebuild
ssh azureuser@172.202.25.203

# En la VM:
cd ~/biblioteca-app
sudo docker compose up -d --build
sudo docker compose ps
```

- ✅ Rápido (5 minutos)
- ⚠️ Solo funciona si cambiaste código, no infraestructura

### Verificación Post-Deploy

```powershell
$IP = "172.202.25.203"

# Frontend
Invoke-RestMethod "http://${IP}:4173"

# Identity API Swagger
Invoke-RestMethod "http://${IP}:5132/swagger"

# Catalog Service
Invoke-RestMethod "http://${IP}:3002/api/catalog/health"

# Chatbot Service
Invoke-RestMethod "http://${IP}:3003/api/chatbot/health"

# RabbitMQ Management
# Abre en navegador: http://${IP}:15672
# Usuario: guest, Password: guest
```

### Troubleshooting en Azure

```powershell
# Conectar a VM
ssh azureuser@172.202.25.203

# Ver estado de contenedores
sudo docker compose ps

# Ver logs
sudo docker compose logs --tail=100 chatbot-service
sudo docker compose logs --tail=100 catalog-service
sudo docker compose logs --tail=100 identity-service

# Reiniciar un servicio
sudo docker compose restart chatbot-service

# Reconstruir un servicio
sudo docker compose up -d --build chatbot-service
```

## 13. Despliegue Automatizado en AKS - Script `deploy-aks.ps1`

Se ha creado un script PowerShell completamente automatizado para desplegar toda la arquitectura en Azure Kubernetes Service (AKS) con un único comando:

```powershell
.\azure\deploy-aks.ps1
```

### Arquitectura de Despliegue AKS

```mermaid
flowchart TB
  Dev["Equipo local"] --> Script["deploy-aks.ps1"]
  Script --> Validate["Valida CLI tools<br/>(kubectl, docker, az)"]
  Script --> LoadEnv["Lee .env con<br/>API keys"]
  Script --> BuildImages["Build & Push<br/>imágenes a ACR"]
  
  BuildImages --> CatalogImg["catalog-service<br/>imagen"]
  BuildImages --> ChatbotImg["chatbot-service<br/>imagen"]
  BuildImages --> IdentityImg["identity-service<br/>imagen"]
  BuildImages --> FrontendImg["biblioteca-frontend<br/>imagen"]
  
  Script --> CreateSecrets["Crea secretos<br/>Kubernetes"]
  Script --> ApplyManifests["Aplica manifiestos<br/>con Kustomize"]
  Script --> UpdateDeployments["Actualiza<br/>deployments"]
  Script --> WaitRollout["Espera rollout<br/>de pods"]
  Script --> InitDB["Init PostgreSQL<br/>(opcional)"]
  
  WaitRollout --> Ingress["Ingress IP<br/>52.158.169.2"]
  Ingress --> URL["Acceso en<br/>http://52.158.169.2"]
```

### Características del Script Automatizado

El script realiza las siguientes acciones de forma completamente automática:

1. **Validación de entorno**
   - Verifica que `kubectl`, `docker` y `az CLI` estén instalados
   - Valida autenticación en Azure CLI

2. **Generación de versiones**
   - Crea tag único con timestamp: `aks-20260522-120000`

3. **Construcción de imágenes Docker**
   - Compila los 3 microservicios backend
   - Compila frontend inyectando IP del ingress como env var
   - Empuja todas las imágenes a Azure Container Registry (ACR)

4. **Gestión de secretos**
   - Inyecta API keys de IA (HF_API_TOKEN, GEMINI_API_KEY, GROQ_API_KEY, OPENROUTER_API_KEY)
   - Inyecta credenciales de base de datos (DB_USER, DB_PASSWORD)
   - Inyecta credenciales RabbitMQ y Redis
   - Inyecta credenciales ACR

5. **Despliegue de servicios**
   - Aplica manifiestos base de Kubernetes con `kubectl apply -k`
   - Crea namespace, configmaps, secrets, deployments, services e ingress

6. **Configuración de red**
   - Obtiene IP pública del ingress
   - Actualiza ConfigMap con IP para CORS y OpenRouter Referer

7. **Gestión de rollout**
   - Actualiza deployments con nuevas imágenes
   - Espera a que todos los pods lleguen a estado `Running`
   - Valida que los servicios estén healthy

8. **Inicialización de base de datos** (opcional con `-initDb`)
   - Detecta si PostgreSQL está vacío
   - Ejecuta `init.sql` de forma automática

### Uso del Script

```powershell
# Despliegue completo (build, push, manifiestos, rollout)
.\azure\deploy-aks.ps1

# Con archivo .env personalizado
.\azure\deploy-aks.ps1 -envFile "C:\custom\.env"

# Skipping Docker build (útil para actualizar solo manifiestos)
.\azure\deploy-aks.ps1 -skipBuild

# Inicializar base de datos en el deployment
.\azure\deploy-aks.ps1 -initDb

# Especificar contexto de Kubernetes
.\azure\deploy-aks.ps1 -kubeContext "aks-biblioteca-edu"

# Combinado
.\azure\deploy-aks.ps1 -skipBuild -initDb -kubeContext "aks-biblioteca-edu"
```

### Ejemplo Completo de Despliegue

```powershell
# 1. Posicionate en el directorio raíz del proyecto
cd "C:\Users\AlexP\OneDrive\Escritorio\Teleco 1"

# 2. Asegura que .env tiene todas las API keys
# (HF_API_TOKEN, GEMINI_API_KEY, GROQ_API_KEY, OPENROUTER_API_KEY, etc)

# 3. Ejecuta el despliegue completo
.\azure\deploy-aks.ps1 -initDb

# 4. Espera los mensajes de éxito:
# [✓] All deployments rolled out successfully in 45.23s
# Access your application at: http://52.158.169.2

# 5. Abre el navegador
Start-Process "http://52.158.169.2"

# 6. Inicia sesión con admin/admin
```

### Verificación Post-Despliegue

```powershell
# Ver todos los pods
kubectl get pods -n biblioteca

# Ver servicios e ingress
kubectl get svc,ingress -n biblioteca

# Ver logs de un servicio específico
kubectl logs -n biblioteca deployment/chatbot-service --tail=100

# Acceder a un pod
kubectl exec -it deployment/catalog-service -n biblioteca -- /bin/sh

# Health checks
Invoke-RestMethod "http://52.158.169.2/api/catalog/health"
Invoke-RestMethod "http://52.158.169.2/api/chatbot/health"
```

### Troubleshooting

```powershell
# Si algo falla, actualiza solo manifiestos sin rebuild
.\azure\deploy-aks.ps1 -skipBuild

# Ver eventos de un pod
kubectl describe pod <pod-name> -n biblioteca

# Ver ConfigMap con IP actual
kubectl get configmap -n biblioteca -o yaml

# Acceder a PostgreSQL
kubectl exec deployment/postgres -n biblioteca -- psql -U postgres -c "SELECT * FROM users;"
```

## 14. AI Providers Integration Flow

```mermaid
sequenceDiagram
  participant U as Usuario
  participant F as Frontend ChatbotWidget
  participant C as Chatbot Service
  participant I as Identity Service
  participant K as Catalog Service
  participant R as Redis Streams
  participant G as Gemini
  participant Q as Groq
  participant O as OpenRouter

  U->>F: Escribe pregunta
  F->>C: POST /api/chatbot/messages con JWT
  C->>I: Introspect token
  I-->>C: Token activo
  C->>R: chat.message.received
  C->>K: GET libros disponibles
  K-->>C: Contexto de catalogo
  C->>G: Intento 1
  alt Gemini responde
    G-->>C: Respuesta IA
  else Gemini falla
    C->>Q: Intento 2
    Q-->>C: Respuesta IA
  else Groq falla
    C->>O: Intento 3
    O-->>C: Respuesta IA
  end
  C->>R: chat.message.completed
  C-->>F: Respuesta + proveedor + modelo
  F-->>U: Muestra respuesta en ventana flotante
```

## 15. Contribuciones del Equipo

Propuesta de distribucion para presentacion del equipo:

- Integrante 1: Frontend React, rutas protegidas y widget `ChatbotWidget`.
- Integrante 2: Microservicio `chatbot-service`, validacion JWT y cliente IA multi-proveedor.
- Integrante 3: Redis Streams, Docker Compose, health checks y verificacion de eventos.
- Integrante 4: Documentacion, diagramas, guia Azure y guion de demostracion.

Si el equipo real tiene otros nombres, reemplazar esta seccion por los nombres y responsabilidades definitivas.

## 16. Guión de Demostración en Vivo

Guion recomendado:

1. Confirmar el despliegue en AKS:

   ```powershell
   kubectl get pods -n biblioteca
   kubectl get ingress -n biblioteca
   ```

2. Abrir el frontend:

   ```text
   http://52.158.169.2
   ```

3. Iniciar sesion:

   ```text
   Usuario: admin
   Password: admin
   ```

4. Abrir el boton flotante del chatbot en la esquina inferior derecha.

5. Preguntar:

   ```text
   Recomiendame un libro disponible sobre arquitectura de software.
   ```

6. Mostrar que la respuesta incluye proveedor/modelo en el widget.

7. Validar health del microservicio:

   ```powershell
   Invoke-RestMethod http://52.158.169.2/api/chatbot/health
   ```

8. Validar Redis Streams:

   ```powershell
   kubectl exec deployment/redis -n biblioteca -- redis-cli XLEN chatbot_events
   kubectl logs deployment/chatbot-service -n biblioteca --tail=120
   ```

9. Mostrar que los eventos `chat.message.received` y `chat.message.completed` fueron procesados.

10. Opcional: mostrar RabbitMQ para eventos del catalogo:

    ```text
    http://localhost:15672
    guest / guest
    ```

## 17. Documentación y Referencias

### Documentos clave en el proyecto:

- [GUIA_DESPLIEGUE_AZURE.md](GUIA_DESPLIEGUE_AZURE.md) - Pasos detallados de despliegue
- [README.md](README.md) - Visión general del proyecto
- [proyecto_resumen.md](proyecto_resumen.md) - Resumen ejecutivo
- [azure/README.md](azure/README.md) - Guía específica de Azure
- [azure/deploy-azure-vm.ps1](azure/deploy-azure-vm.ps1) - Script automático

### Servicios de IA utilizados:

| Servicio | URL | Modelo | Tipo |
|---|---|---|---|
| **Hugging Face** | https://huggingface.co | facebook/bart-large-mnli | Clasificación |
| **Google Gemini** | https://ai.google.dev | gemini-2.5-flash | Chat |
| **Groq Cloud** | https://console.groq.com | llama-3.1-8b-instant | Chat |
| **OpenRouter** | https://openrouter.ai | mistralai/mistral-7b-instruct:free | Chat |

### Tecnologías clave:

- **Microservicios**: Node.js, Express, .NET 10.0
- **Frontend**: React 18, Vite, Tailwind CSS, Axios
- **Persistencia**: PostgreSQL 16
- **Mensajería**: RabbitMQ, Redis Streams, Azure Service Bus (opcional)
- **Cloud**: Microsoft Azure, Docker, PowerShell
- **Testing**: Postman Collections incluidas

## 18. Conclusiones

**Biblioteca U** demuestra la implementación completa de una aplicación moderna empresarial:

✅ **Arquitectura robusta**: Microservicios desacoplados con comunicación asincrónica  
✅ **Seguridad**: Autenticación centralizada con JWT y RBAC  
✅ **Escalabilidad**: Servicios independientes, dockerizados y reproducibles  
✅ **Inteligencia**: Múltiples proveedores de IA con fallback automático  
✅ **Disponibilidad**: Desplegada en nube pública (Azure) con acceso remoto  
✅ **Observabilidad**: Event streaming, health checks y logging  
✅ **Documentación**: Guías, diagramas y scripts automáticos  

El proyecto está **listo para demostración** durante la evaluación.

**IP Publica AKS**: `52.158.169.2`  
**Frontend y APIs**: `http://52.158.169.2`  
**ACR**: `acrbiblioalex25.azurecr.io`  
**AKS**: `aks-biblioteca-edu`  
**Usuario Demo**: `admin` / `admin`  
**Fecha de Despliegue**: Mayo 2026
## Actualizacion AKS, repos separados y CI/CD independiente

La entrega ahora incluye una ruta avanzada de despliegue con Kubernetes en Azure Kubernetes Service. El proyecto queda preparado para separarse en dos repositorios reales:

- `Biblioteca-Frontend`: frontend React/Nginx con Dockerfile, Kubernetes, CI/CD y guia propia.
- `biblioteca-microservicios`: backend distribuido con `identity-service`, `catalog-service`, `chatbot-service`, PostgreSQL, RabbitMQ y Redis Streams, cada uno con Deployment y Service de Kubernetes.

Documentacion agregada:

- `KUBERNETES_AKS_GUIDE.md`: guia central para Azure Education, AKS, ACR, ingress, repos separados y GitHub Actions.
- `Biblioteca-Frontend/DEPLOYMENT_AKS.md`: despliegue independiente del frontend.
- `Biblioteca-Frontend/CI_CD.md`: pipeline frontend.
- `Biblioteca-Frontend/TECHNOLOGIES.md`: tecnologias frontend.
- `biblioteca-microservicios/DEPLOYMENT_AKS.md`: despliegue backend/microservicios.
- `biblioteca-microservicios/CI_CD.md`: pipeline backend.
- `biblioteca-microservicios/TECHNOLOGIES.md`: tecnologias backend.

Script agregado:

```powershell
.\azure\create-aks-education.ps1
```

Este script crea Resource Group, Azure Container Registry Basic y AKS con un nodo para mantener el despliegue razonable en Azure Education.

Validaciones realizadas para esta actualizacion:

- Render de Kubernetes backend con `kubectl kustomize k8s/overlays/aks-no-domain`.
- Render de Kubernetes frontend con `kubectl kustomize k8s/overlays/aks-no-domain`.
- Despliegue AKS real con todos los pods `1/1 Running`.
- Health checks publicos: `/health`, `/api/catalog/health`, `/api/chatbot/health`.
- Prueba real de chatbot con JWT usando Gemini y Redis Streams.
- Redis Streams verificado con `XLEN chatbot_events`.
- Sintaxis PowerShell de scripts Azure.
- `npm run lint` y `npm run build` en frontend.
- `dotnet test` en Identity Service.
- Build Docker de Identity Service con endpoint `/health` para probes de Kubernetes.
