# Biblioteca U - Project Overview

**Ingeniería de Sistemas | Parcial I - 2026**  
**Universidad de los Llanos | Facultad de Ciencias Básicas e Ingenierías**

---

## 1. Problem Statement

### Desafíos Identificados

La Universidad de los Llanos requiere una **plataforma integral de gestión de biblioteca** que aborde múltiples aspectos del desarrollo de software moderno:

#### **Problemas Funcionales**
- Necesidad de **autenticación centralizada** que sirva múltiples servicios independientes
- Gestión eficiente del **catálogo de libros** con búsqueda y filtrado avanzados
- Falta de un **asistente inteligente** que responda preguntas de usuarios en lenguaje natural
- Recomendaciones de libros basadas en **inteligencia artificial** sin inversión en infraestructura propia

#### **Problemas Técnicos**
- Dificultad para **comunicación asincrónica** entre microservicios sin aumentar costos
- Necesidad de **reproducibilidad** de la infraestructura en múltiples entornos
- Falta de **escalabilidad** en la arquitectura monolítica tradicional
- Dependencia de un único proveedor de IA, sin fallback si el servicio falla

#### **Problemas Empresariales**
- Aplicación debe estar **accesible públicamente** durante la presentación
- Debe demostrar uso real de **servicios en la nube** (Azure)
- Infraestructura debe ser **reproducible y auditable**
- Solución debe ser **demostrablecompletar en tiempo real** sin configuración manual

### Objetivos del Proyecto

✅ Crear un sistema **modular y desacoplado** con microservicios  
✅ Integrar **múltiples proveedores de IA** con fallback automático  
✅ Implementar **comunicación asincrónica** sin costo adicional  
✅ Desplegar en **nube pública** con acceso remoto  
✅ Documentar arquitectura con **diagramas y guías reproducibles**

---

## 2. Proposed Solution

### Arquitectura de Microservicios Desacoplada

La solución implementa una arquitectura moderna basada en **microservicios independientes**, cada uno responsable de un dominio de negocio específico:

```
┌─────────────────────────────────────────────────────────────┐
│                    Frontend (React + Vite)                   │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Pages: Login | Register | Catalog | Admin | Chatbot  │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
         │                      │                    │
         ▼                      ▼                    ▼
    ┌─────────────┐      ┌──────────────┐      ┌──────────────┐
    │   Identity  │      │   Catalog    │      │   Chatbot    │
    │ Service     │      │   Service    │      │   Service    │
    │ (.NET 10.0) │      │ (Node.js 18) │      │ (Node.js 20) │
    └─────────────┘      └──────────────┘      └──────────────┘
         │                      │                    │
         └──────────────────────┼────────────────────┘
                                │
                    ┌───────────┴────────────┐
                    │                        │
                    ▼                        ▼
              ┌──────────────┐      ┌─────────────────┐
              │ PostgreSQL   │      │  Redis Streams  │
              │ (Datos)      │      │  (Event Log)    │
              └──────────────┘      └─────────────────┘
```

### Características Principales

#### **1. Autenticación Centralizada (Identity Service)**
- Sistema JWT con roles y permisos (RBAC)
- Integración con PostgreSQL para persistencia
- Endpoints: `/auth/login`, `/auth/register`, `/auth/me`
- Validación de tokens en microservicios downstream

#### **2. Catálogo de Libros (Catalog Service)**
- API RESTful con búsqueda, filtrado y paginación
- Integración con **Hugging Face Inference API** para recomendaciones
- Clasificación MNLI (Multi-Class Natural Language Inference)
- Event stream con RabbitMQ para auditoría

#### **3. Asistente Conversacional (Chatbot Service)**
- Microservicio independiente para chat en tiempo real
- Soporte para múltiples proveedores de IA:
  - **Google Gemini** (principal)
  - **Groq Cloud** (fallback 1)
  - **OpenRouter** (fallback 2)
  - **Respuestas locales** (fallback final)
- Contexto dinámico del catálogo
- Event streaming con Redis Streams

#### **4. Capas de Persistencia**
- **PostgreSQL**: Base de datos relacional para usuarios, roles, libros
- **Redis Streams**: Event log para auditoría de chatbot
- **RabbitMQ**: Message broker para eventos del catálogo

#### **5. Infraestructura**
- **Docker Compose**: Orquestación local de 7 contenedores para desarrollo
- **Kubernetes (AKS)**: Orquestación en nube de contenedores con auto-scaling
- **Kustomize**: Gestión de manifiestos para múltiples entornos (dev, prod)
- **Azure Container Registry**: Registro privado de imágenes Docker

### Ventajas de la Solución

| Aspecto | Ventaja |
|--------|---------|
| **Escalabilidad** | Cada servicio escala independientemente |
| **Resiliencia** | Fallback automático si un proveedor IA falla |
| **Reproducibilidad** | Misma stack local que en producción (Docker) |
| **Costo** | Servicios IA gratuitos/freemium, Redis gratis |
| **Demostración** | Acceso público sin firewall en Azure |

---

## 3. Functional MVP

### Funcionalidades Implementadas

#### **Gestión de Usuarios**
- ✅ Registro con validación de email
- ✅ Login con JWT
- ✅ Control de sesiones
- ✅ RBAC (Admin, User)

#### **Catálogo de Libros**
- ✅ Listado paginado de libros
- ✅ Búsqueda por título, autor, categoría
- ✅ Filtros avanzados
- ✅ Recomendador IA (Hugging Face)
- ✅ Disponibilidad en tiempo real

#### **Recomendador IA**
- ✅ Clasificación MNLI de libros relevantes
- ✅ Puntaje de relevancia 0-1
- ✅ Respuestas limitadas a 5 recomendaciones
- ✅ Fallback local si Hugging Face falla

#### **Chatbot Conversacional**
- ✅ Widget flotante en la interfaz
- ✅ Chat en tiempo real con persistencia
- ✅ Preguntas en lenguaje natural
- ✅ Respuestas contextualizadas del catálogo
- ✅ Múltiples proveedores IA con fallback

#### **Event Streaming**
- ✅ RabbitMQ para eventos de catálogo
- ✅ Redis Streams para eventos de chatbot
- ✅ Auditoría completa de interacciones
- ✅ Soporte para Azure Service Bus (opcional)

### Stack Completo

```
Frontend:      React 18 + Vite + Tailwind CSS + Axios
Backend Auth:  .NET 10.0 + PostgreSQL
Backend API:   Node.js 18 + Express.js
Backend Chat:  Node.js 20 + Express.js
Datos:         PostgreSQL 16 Alpine
Cache/Stream:  Redis 7 Alpine
Broker:        RabbitMQ 3 Management Alpine
Orquestación:  Docker Compose (local) / Kubernetes AKS (cloud)
Cloud:         Azure Kubernetes Service (AKS)
IaC:           PowerShell + Azure CLI + Kustomize
```

### Verificación Local

```powershell
# Levantar stack completo con Docker Compose
docker compose up -d --build

# Verificar servicios
docker compose ps
curl http://localhost:4173
curl http://localhost:3002/api/catalog/health
curl http://localhost:3003/api/chatbot/health

# Verificar eventos
docker compose exec -T redis redis-cli XLEN chatbot_events
```

### Verificación en Kubernetes (AKS)

```bash
# Obtener credenciales del cluster
az aks get-credentials --resource-group rg-biblioteca-aks-eastus2 --name biblioteca-aks

# Verificar pods
kubectl get pods -n biblioteca
kubectl get services -n biblioteca
kubectl get deployments -n biblioteca

# Ver logs
kubectl logs -n biblioteca -l app=identity-service
kubectl logs -n biblioteca -l app=catalog-service
kubectl logs -n biblioteca -l app=chatbot-service

# Acceder al servicio frontend (LoadBalancer IP)
kubectl get service frontend -n biblioteca
curl http://<EXTERNAL-IP>:4173
```

---

## 4. Cloud Infrastructure Diagram (AKS)

```mermaid
flowchart LR
  User["👤 Usuario<br/>Navegador"]
  DNS["🌐 Dominio / IP<br/>LoadBalancer IP"]
  
  User -->|HTTP/HTTPS| DNS
  
  subgraph AzureRegion["🔷 Azure - Región East US 2"]
    subgraph NSG["Network Security Group<br/>Puertos: 80, 443"]
      LB["Azure Load Balancer<br/>Public IP"]
    end
    
    subgraph AKSCluster["☸️ Kubernetes Cluster (AKS)"]
      Ingress["Ingress Controller<br/>Nginx"]
      
      subgraph Services["Kubernetes Services"]
        FrontendSvc["Service: frontend<br/>LoadBalancer"]
        IdentitySvc["Service: identity<br/>ClusterIP"]
        CatalogSvc["Service: catalog<br/>ClusterIP"]
        ChatbotSvc["Service: chatbot<br/>ClusterIP"]
      end
      
      subgraph Pods["Microservices Pods"]
        Frontend["Frontend Pods<br/>Nginx + React<br/>replicas: 2"]
        Identity["Identity Pods<br/>.NET 10.0<br/>replicas: 2"]
        Catalog["Catalog Pods<br/>Node.js<br/>replicas: 3"]
        Chatbot["Chatbot Pods<br/>Node.js<br/>replicas: 2"]
      end
      
      subgraph Stateful["Stateful Services"]
        Postgres["PostgreSQL<br/>Persistent Volume"]
        Redis["Redis<br/>Persistent Volume"]
        Rabbit["RabbitMQ<br/>Persistent Volume"]
      end
      
      subgraph Storage["Azure Managed Disks"]
        Disks["PersistentVolumeClaims<br/>PostgreSQL, Redis, RabbitMQ"]
      end
    end
  end
  
  DNS --> LB
  LB --> NSG
  NSG --> Ingress
  Ingress --> FrontendSvc
  
  FrontendSvc --> Frontend
  IdentitySvc --> Identity
  CatalogSvc --> Catalog
  ChatbotSvc --> Chatbot
  
  Frontend --> IdentitySvc
  Frontend --> CatalogSvc
  Frontend --> ChatbotSvc
  
  Identity --> Postgres
  Catalog --> Postgres
  Catalog --> Rabbit
  Chatbot --> Redis
  Chatbot --> IdentitySvc
  Chatbot --> CatalogSvc
  
  Postgres --> Disks
  Redis --> Disks
  Rabbit --> Disks
  
  External["Servicios Externos IA"]
  Catalog -->|HTTP| HF["🤗 Hugging Face"]
  Chatbot -->|HTTP| Gemini["🔵 Google Gemini"]
  Chatbot -->|HTTP| Groq["⚡ Groq Cloud"]
  Chatbot -->|HTTP| OpenRouter["🤖 OpenRouter"]
  
  HF --> External
  Gemini --> External
  Groq --> External
  OpenRouter --> External
  
  style AzureRegion fill:#0078d4,stroke:#004578,color:#fff
  style AKSCluster fill:#326ce5,stroke:#1a3a99,color:#fff
  style Pods fill:#2496ed,stroke:#0078d4,color:#fff
  style Stateful fill:#336791,stroke:#1b5c8c,color:#fff
  style External fill:#ff9500,stroke:#cc7700,color:#fff
```

---

## 5. Application Architecture Diagram

```mermaid
flowchart TB
  subgraph Frontend["Frontend (React + Vite)"]
    Pages["Pages:<br/>- Login<br/>- Register<br/>- Catalog<br/>- Admin<br/>- Chatbot"]
    
    AuthAPI["auth.api.js"]
    CatalogAPI["catalog.api.js"]
    ChatbotAPI["chatbot.api.js"]
    
    AuthContext["AuthContext<br/>JWT Storage"]
    Hooks["Hooks:<br/>- useAuth<br/>- useBooks<br/>- useRoles"]
  end
  
  subgraph IdentityService["Identity Service (.NET)"]
    AuthController["AuthController"]
    RoleController["RoleController"]
    UserService["UserService"]
    JwtMiddleware["JWT Validation"]
  end
  
  subgraph CatalogService["Catalog Service (Node.js)"]
    BookController["BookController"]
    BookService["BookService"]
    AIService["AIService<br/>Hugging Face"]
    RabbitMQService["RabbitMQService<br/>Event Publisher"]
  end
  
  subgraph ChatbotService["Chatbot Service (Node.js)"]
    ChatController["ChatController"]
    ChatService["ChatService"]
    JwtValidator["JWT Validator"]
    AIRouter["AI Fallback Router<br/>Gemini → Groq → OpenRouter"]
    RedisService["Redis Streams<br/>Event Logger"]
  end
  
  subgraph Database["PostgreSQL 16"]
    Users["USERS"]
    Roles["ROLES"]
    Books["BOOKS"]
    UserRoles["USER_ROLES"]
  end
  
  Pages --> AuthAPI
  Pages --> CatalogAPI
  Pages --> ChatbotAPI
  
  AuthAPI --> AuthController
  CatalogAPI --> BookController
  ChatbotAPI --> ChatController
  
  AuthController --> JwtMiddleware
  BookController --> BookService
  ChatController --> JwtValidator
  
  JwtValidator --> IdentityService
  BookService --> AIService
  BookService --> RabbitMQService
  ChatService --> AIRouter
  ChatService --> RedisService
  ChatService --> BookService
  
  AuthController --> UserService
  UserService --> Users
  UserService --> Roles
  BookService --> Books
  
  AuthContext --> JwtMiddleware
  Hooks --> AuthContext
  
  style Frontend fill:#61dafb,stroke:#1b5c8c,color:#000
  style IdentityService fill:#512bd4,stroke:#2b1d5f,color:#fff
  style CatalogService fill:#68a063,stroke:#34502d,color:#fff
  style ChatbotService fill:#f5a623,stroke:#9e5e1f,color:#000
  style Database fill:#336791,stroke:#19364a,color:#fff
```

---

## 6. Data Architecture Diagram

```mermaid
erDiagram
  USERS ||--o{ USER_ROLES : "has"
  ROLES ||--o{ USER_ROLES : "assigned"
  ROLES ||--o{ ROLE_PERMISSIONS : "grants"
  PERMISSIONS ||--o{ ROLE_PERMISSIONS : "contains"
  BOOKS ||--o{ BOOK_AVAILABILITY : "tracks"
  USERS ||--o{ CHAT_MESSAGES : "sends"
  CHAT_MESSAGES ||--o{ CHATBOT_EVENTS : "logs"

  USERS {
    uuid id PK
    string username UK
    string email UK
    string password_hash
    string status
    timestamp created_at
    timestamp updated_at
  }

  ROLES {
    uuid id PK
    string name UK
    string description
  }

  USER_ROLES {
    uuid id PK
    uuid user_id FK
    uuid role_id FK
    timestamp assigned_at
  }

  PERMISSIONS {
    uuid id PK
    string code UK
    string description
  }

  ROLE_PERMISSIONS {
    uuid id PK
    uuid role_id FK
    uuid permission_id FK
  }

  BOOKS {
    uuid id PK
    string title
    string author
    json categories
    text description
    int total_copies
    int available_copies
    timestamp created_at
  }

  BOOK_AVAILABILITY {
    uuid id PK
    uuid book_id FK
    timestamp reservation_date
    string status
  }

  CHAT_MESSAGES {
    uuid id PK
    uuid user_id FK
    string message
    string response
    string ai_provider
    string ai_model
    timestamp created_at
  }

  CHATBOT_EVENTS {
    string id PK "stream_id"
    string event_type
    json payload
    timestamp created_at
    string status
  }
```

**Ubicación de datos:**
- **PostgreSQL**: USERS, ROLES, BOOKS, PERMISSIONS (persistencia relacional)
- **Redis Streams**: CHATBOT_EVENTS (event log en tiempo real)
- **RabbitMQ**: BOOK_EVENTS (mensajería asincrónica)

---

## 7. Container Orchestration Architecture (Kubernetes)

```mermaid
flowchart TB
  subgraph K8sCluster["Kubernetes Cluster (AKS)"]
    subgraph Namespace["Namespace: biblioteca"]
      subgraph Microservices["Microservicios (Deployments)"]
        FrontendDeploy["Frontend Deployment<br/>replicas: 2<br/>Nginx + React"]
        IdentityDeploy["Identity Deployment<br/>replicas: 2<br/>.NET 10.0"]
        CatalogDeploy["Catalog Deployment<br/>replicas: 3<br/>Node.js 18"]
        ChatbotDeploy["Chatbot Deployment<br/>replicas: 2<br/>Node.js 20"]
      end
      
      subgraph Stateful["Stateful Services"]
        PostgresStateful["PostgreSQL StatefulSet<br/>replicas: 1<br/>Persistent Volume"]
        RedisStateful["Redis StatefulSet<br/>replicas: 1<br/>Persistent Volume"]
        RabbitStateful["RabbitMQ StatefulSet<br/>replicas: 1<br/>Persistent Volume"]
      end
      
      subgraph Services["Kubernetes Services"]
        FrontendSvc["Service: frontend<br/>Type: LoadBalancer<br/>Port: 4173"]
        IdentitySvc["Service: identity<br/>Type: ClusterIP<br/>Port: 5132"]
        CatalogSvc["Service: catalog<br/>Type: ClusterIP<br/>Port: 3002"]
        ChatbotSvc["Service: chatbot<br/>Type: ClusterIP<br/>Port: 3003"]
      end
      
      subgraph Ingress["Ingress"]
        IngressController["Ingress Controller<br/>nginx-ingress"]
      end
    end
  end
  
  FrontendDeploy --> FrontendSvc
  IdentityDeploy --> IdentitySvc
  CatalogDeploy --> CatalogSvc
  ChatbotDeploy --> ChatbotSvc
  
  IdentityDeploy --> PostgresStateful
  CatalogDeploy --> PostgresStateful
  CatalogDeploy --> RabbitStateful
  ChatbotDeploy --> RedisStateful
  ChatbotDeploy --> IdentitySvc
  ChatbotDeploy --> CatalogSvc
  
  IngressController --> FrontendSvc
  
  style K8sCluster fill:#326ce5,stroke:#1a3a99,color:#fff
  style Microservices fill:#2496ed,stroke:#0078d4,color:#fff
  style Stateful fill:#336791,stroke:#1b5c8c,color:#fff
  style Services fill:#00a4ef,stroke:#0078b5,color:#fff
```

### Orquestación con Kustomize

```
k8s/
├─ base/
│  ├─ deployment.yaml              # Template base de microservicios
│  ├─ service.yaml                 # Services (ClusterIP, LoadBalancer)
│  ├─ statefulset.yaml             # PostgreSQL, Redis, RabbitMQ
│  ├─ ingress.yaml                 # Ingress configuration
│  ├─ configmap.yaml               # Environment config
│  ├─ secret.template.yaml         # API keys (template)
│  ├─ namespace.yaml               # Namespace: biblioteca
│  └─ kustomization.yaml           # Kustomize configuration
│
└─ overlays/
   ├─ aks/                         # Production - Azure AKS
   │  ├─ kustomization.yaml
   │  ├─ replicas.yaml             # Prod: 2-3 replicas
   │  └─ resources.yaml            # Prod: CPU/Memory limits
   │
   └─ aks-no-domain/               # Alternative sin dominio
      ├─ kustomization.yaml
      └─ ingress-patch.yaml        # IP pública sin DNS

# Deploy a Kubernetes
kubectl apply -k k8s/overlays/aks/

# Verificar despliegue
kubectl get deployments -n biblioteca
kubectl get pods -n biblioteca
kubectl get services -n biblioteca
```

---

## 8. Azure Deployment Architecture (AKS)

```mermaid
flowchart TB
  LocalMachine["💻 Máquina Local<br/>PowerShell / Bash"]
  
  Script["azure/create-aks-education.ps1<br/>📜 Script Automatizado"]
  
  AzureCLI["az CLI + kubectl<br/>Autenticación"]
  
  subgraph AzureSubscription["☁️ Azure Subscription"]
    RG["Resource Group<br/>rg-biblioteca-aks-eastus2"]
    
    subgraph Network["Networking"]
      Vnet["Virtual Network<br/>10.0.0.0/8"]
      PublicIP["Public IP (Ingress)<br/>LoadBalancer IP"]
      NSG["Network Security Group<br/>Puertos: 80, 443"]
    end
    
    subgraph AKSCluster["🔷 AKS Cluster"]
      ControlPlane["Control Plane<br/>(Managed by Azure)"]
      
      subgraph NodePool["Node Pool"]
        Node1["Node 1<br/>Standard_B2s"]
        Node2["Node 2<br/>Standard_B2s"]
        Node3["Node 3<br/>Standard_B2s"]
      end
      
      subgraph K8sResources["Kubernetes Resources"]
        Deployments["Deployments<br/>(Microservicios)"]
        StatefulSets["StatefulSets<br/>(BD y colas)"]
        Services["Services"]
        Ingress["Ingress"]
      end
    end
    
    subgraph Storage["Storage"]
      ACR["Azure Container Registry<br/>Imágenes Docker"]
      AzureDisks["Azure Managed Disks<br/>PersistentVolumes"]
    end
  end
  
  LocalMachine --> Script
  Script --> AzureCLI
  AzureCLI --> AzureSubscription
  
  AzureSubscription --> RG
  RG --> Network
  RG --> AKSCluster
  RG --> Storage
  
  AKSCluster --> ControlPlane
  ControlPlane --> NodePool
  NodePool --> K8sResources
  
  Node1 --> ACR
  Node2 --> ACR
  Node3 --> ACR
  
  K8sResources --> AzureDisks
  
  PublicIP --> Ingress
  Ingress --> Services
  Services --> Deployments
  Services --> StatefulSets
  
  InternetUsers["🌍 Usuarios en Internet"]
  InternetUsers -->|HTTPS| PublicIP
  
  style LocalMachine fill:#444,stroke:#000,color:#fff
  style AzureSubscription fill:#0078d4,stroke:#004578,color:#fff
  style AKSCluster fill:#326ce5,stroke:#1a3a99,color:#fff
  style K8sResources fill:#2496ed,stroke:#0078d4,color:#fff
  style Storage fill:#107c10,stroke:#005a9e,color:#fff
```

### Flujo de Deployment

```
1. Local PowerShell ejecuta script de creación AKS
   ↓
2. Az CLI autentica con Azure
   ↓
3. Crea Resource Group
   ↓
4. Provee AKS cluster con 3 nodes
   ↓
5. Configura networking (vnet, NSG, PublicIP)
   ↓
6. Obtiene kubeconfig (credenciales)
   ↓
7. Construye y sube imágenes a Azure Container Registry
   ↓
8. Deploy manifiestos Kubernetes (kustomize)
   ↓
9. Crea StatefulSets para BD y colas
   ↓
10. Expone servicio via LoadBalancer/Ingress
    ↓
11. Cluster completamente operativo (auto-scaling habilitado)
    ↓
12. Acceso público en LoadBalancer IP o dominio personalizado
```

---

## 9. AI Integration Flow

```mermaid
sequenceDiagram
  participant U as Usuario
  participant FE as Frontend
  participant I as Identity Service
  participant C as Catalog Service
  participant CAI as Chatbot AI Service
  participant RedisS as Redis Streams
  participant Gemini as Google Gemini API
  participant Groq as Groq Cloud API
  participant OR as OpenRouter API
  participant Local as Local Fallback

  U->>FE: Hacer pregunta en chatbot
  FE->>CAI: POST /api/chatbot/messages {jwt, question}
  
  CAI->>I: Validar JWT token
  I-->>CAI: ✓ Token válido
  
  CAI->>RedisS: Publicar evento: "chat.message.received"
  RedisS-->>CAI: ✓ Evento encolado
  
  CAI->>C: GET /api/catalog/random?limit=10
  C-->>CAI: Catálogo de contexto
  
  Note over CAI: Construir prompt con contexto
  
  CAI->>Gemini: POST /generateContent {prompt}
  
  alt Gemini responde ✓
    Gemini-->>CAI: Respuesta IA
    CAI->>RedisS: Publicar: "chat.message.completed"
  else Gemini timeout/error
    CAI->>Groq: POST /chat/completions {prompt}
    
    alt Groq responde ✓
      Groq-->>CAI: Respuesta IA
      CAI->>RedisS: Publicar: "chat.message.completed"
    else Groq timeout/error
      CAI->>OR: POST /chat/completions {prompt}
      
      alt OpenRouter responde ✓
        OR-->>CAI: Respuesta IA
        CAI->>RedisS: Publicar: "chat.message.completed"
      else OpenRouter timeout/error
        CAI->>Local: Generar respuesta local
        Local-->>CAI: Respuesta predefinida
        CAI->>RedisS: Publicar: "chat.message.completed_local"
      end
    end
  end
  
  CAI-->>FE: {response, provider, model, timestamp}
  FE->>U: Mostrar respuesta en widget
  
  Note over RedisS: Stream "chatbot_events" con historial completo
```

### Lógica de Fallback

```
┌─ Intento 1: Google Gemini
│  ├─ OK? → Respuesta IA + "gemini-2.5-flash"
│  └─ Error? → Siguiente
│
├─ Intento 2: Groq Cloud
│  ├─ OK? → Respuesta IA + "llama-3.1-8b-instant"
│  └─ Error? → Siguiente
│
├─ Intento 3: OpenRouter
│  ├─ OK? → Respuesta IA + "mistralai/mistral-7b-instruct:free"
│  └─ Error? → Siguiente
│
└─ Intento 4: Local Fallback
   └─ Respuesta controlada + "local-fallback"
```

**Configuración en .env:**
```env
CHAT_PROVIDER=gemini                    # Proveedor preferente
GEMINI_API_KEY=AIzaSy...                # Gemini key
GROQ_API_KEY=gsk_...                    # Groq key (opcional)
OPENROUTER_API_KEY=sk-...               # OpenRouter key (opcional)
```

---

## 10. Team Contributions

### Distribución de Responsabilidades

```
┌────────────────────────────────────────────────────────┐
│          EQUIPO BIBLIOTECA U - 2026                    │
└────────────────────────────────────────────────────────┘

Joshua 1: Frontend Developer
├─ React components (Pages, ChatbotWidget, BookCard)
├─ Tailwind CSS styling y responsive design
├─ API clients (auth.api.js, catalog.api.js, chatbot.api.js)
├─ Context y Hooks (useAuth, useBooks, useRoles)
├─ Build con Vite y deploy en Nginx
└─ Testing: navegación, autenticación, búsqueda

Steve 2: Backend Developer (IA, Chatbot & DevOps)
├─ Microservicio chatbot-service (Node.js)
├─ Integración con múltiples proveedores IA
├─ Validación JWT contra Identity Service
├─ Lógica de fallback automático
├─ Redis Streams event logging
├─ Docker Compose orchestration
├─ Azure deployment automation (PowerShell)
├─ cloud-init provisioning
├─ Network Security Group configuration
└─ Testing: chat flow, AI providers, fallback, deployment

Juan 3: Backend Developer (Catálogo)
├─ Microservicio catalog-service (Node.js)
├─ Integración con Hugging Face API
├─ API REST: búsqueda, filtrado, paginación
├─ RabbitMQ event publisher
├─ Microservicio Identity (.NET)
├─ PostgreSQL schema y migrations
├─ Health checks y logging
└─ Testing: catalog operations, performance
```

### Hitos Clave

| Fase | Responsable | Entregable | Plazo |
|------|-----------|-----------|-------|
| **Especificación** | Juan | Problem Statement + Arquitectura | Semana 1 |
| **Frontend Base** | Joshua | Vite + React + Tailwind + Routing | Semana 2 |
| **Backend Auth** | Juan | Identity Service .NET + PostgreSQL | Semana 2 |
| **Backend Catalog** | Juan | Catalog API + Hugging Face + RabbitMQ | Semana 3 |
| **Backend Chatbot** | Steve | Chatbot Service + IA Providers + Redis | Semana 3 |
| **Integración Local** | Todos | Docker Compose + Testing + Bugs | Semana 4 |
| **Deploy Azure** | Steve | Script PowerShell + VM + Acceso público | Semana 5 |
| **Testing & QA** | Todos | Verificación en nube + Demo script | Semana 5 |
| **Presentación** | Todos | Demo en vivo + Explicación | Semana 6 |

### Tecnologías por Rol

```
Frontend Developer:
├─ React 18, Vite, Tailwind CSS
├─ Axios, localStorage, JWT parsing
├─ Responsive design, UX/UI
└─ Testing: Vitest, React Testing Library

Backend - Chatbot:
├─ Node.js 20, Express.js
├─ Redis client, async/await
├─ HTTP clients (axios)
├─ Testing: Jest, Mocha

Backend - Catálogo:
├─ Node.js 18, Express.js
├─ PostgreSQL client (pg)
├─ RabbitMQ amqplib
├─ Testing: Jest, Mocha

Backend - Auth:
├─ .NET 10.0, C#
├─ Entity Framework Core
├─ JWT authentication
├─ Swagger/OpenAPI

DevOps:
├─ Docker, Docker Compose
├─ PowerShell, Azure CLI
├─ cloud-init, SSH/SCP
├─ Markdown documentation
```

### Comunicación y Seguimiento

```
Reuniones Semanales:
├─ Lunes: Planning + Sprint goals
├─ Miércoles: Progress check (stand-up)
└─ Viernes: Demo + Retrospective

Repositorio Compartido:
├─ .git con branches por feature
├─ Code review antes de merge
├─ Issues para bugs y tareas
└─ Wiki para documentación

Monitoreo de Progreso:
├─ Tablero Kanban (todo → doing → done)
├─ Test coverage > 70%
├─ Performance < 500ms latency
└─ 0 critical bugs antes de presentación
```

---

## Conclusión

**Biblioteca U** es un proyecto educativo que implementa las **mejores prácticas de desarrollo moderno**:

✅ **Arquitectura**: Microservicios desacoplados  
✅ **Frontend**: SPA moderna con React  
✅ **Backend**: Múltiples servicios independientes  
✅ **IA**: Múltiples proveedores con fallback  
✅ **Cloud**: Despliegue en Azure totalmente automatizado  
✅ **Mensajería**: Event streaming asincrónico  
✅ **Documentación**: Diagramas y guías reproducibles  

El proyecto está **listo para demostración** en la evaluación final.

---

**Documento generado**: Mayo 2026  
**Versión**: 2.0  
**Estado**: ✅ Completo y operativo  
**IP Pública**: `http://52.158.169.2/`
## Actualizacion: Kubernetes, AKS y repositorios separados

La arquitectura ahora incluye una ruta avanzada de despliegue en Azure Kubernetes Service con repositorios independientes:

- `Biblioteca-Frontend`: frontend React con Dockerfile, manifiestos Kubernetes, pipeline GitHub Actions y despliegue independiente.
- `biblioteca-microservicios`: backend distribuido con Identity, Catalog, Chatbot, PostgreSQL, RabbitMQ y Redis Streams, todos definidos como recursos Kubernetes.

Archivos clave:

- `KUBERNETES_AKS_GUIDE.md`
- `GUIA_AKS_EDUCATION_PASO_A_PASO.md`
- `azure/create-aks-education.ps1`
- `Biblioteca-Frontend/k8s/`
- `Biblioteca-Frontend/.github/workflows/frontend-aks-ci-cd.yml`
- `biblioteca-microservicios/k8s/`
- `biblioteca-microservicios/.github/workflows/backend-aks-ci-cd.yml`

Diagrama AKS resumido:

```mermaid
flowchart LR
  FERepo["Repo Frontend"] --> ACR["Azure Container Registry"]
  BERepo["Repo Backend"] --> ACR
  ACR --> AKS["Azure Kubernetes Service"]
  AKS --> FE["biblioteca-frontend"]
  AKS --> ID["identity-service"]
  AKS --> CAT["catalog-service"]
  AKS --> CHAT["chatbot-service"]
  ID --> PG["PostgreSQL"]
  CAT --> PG
  CAT --> RAB["RabbitMQ"]
  CHAT --> REDIS["Redis Streams"]
```

La ruta AKS complementa el despliegue existente en Azure VM. Para Azure Education se recomienda iniciar con ACR Basic, un nodo AKS y recursos pequenos.
