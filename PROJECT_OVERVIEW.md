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
- **Docker Compose**: Orquestación local de 7 contenedores
- **Azure VM**: Despliegue en nube con automatización PowerShell
- **Cloud-init**: Provisioning automático de dependencias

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
Orquestación:  Docker Compose
Cloud:         Azure VM (Ubuntu 22.04)
IaC:           PowerShell + Azure CLI
```

### Prueba Rápida

```powershell
# Levantar stack completo
docker compose up -d --build

# Verificar servicios
docker compose ps
curl http://localhost:4173
curl http://localhost:3002/api/catalog/health
curl http://localhost:3003/api/chatbot/health

# Verificar eventos
docker compose exec -T redis redis-cli XLEN chatbot_events
```

---

## 4. Cloud Infrastructure Diagram

```mermaid
flowchart LR
  User["👤 Usuario<br/>Navegador"]
  DNS["🌐 DNS / IP<br/>172.202.25.203"]
  
  User -->|HTTP/HTTPS| DNS
  
  subgraph AzureRegion["🔷 Azure - Región East US 2"]
    subgraph NSG["Network Security Group<br/>Puertos abiertos: 4173,5132,3002,3003,15672"]
      VM["Ubuntu 22.04 VM<br/>Standard_B2s"]
    end
  end
  
  DNS --> NSG
  
  subgraph Docker["🐳 Docker Engine en VM"]
    Frontend["Frontend Nginx<br/>:4173"]
    Identity["Identity API .NET<br/>:5132"]
    Catalog["Catalog API Node<br/>:3002"]
    Chatbot["Chatbot API Node<br/>:3003"]
    
    subgraph Internal["Internal Network"]
      Postgres["PostgreSQL 16<br/>:5432"]
      Redis["Redis Streams<br/>:6379"]
      Rabbit["RabbitMQ<br/>:5672"]
    end
  end
  
  VM --> Frontend
  VM --> Identity
  VM --> Catalog
  VM --> Chatbot
  VM --> Internal
  
  Frontend --> Identity
  Frontend --> Catalog
  Frontend --> Chatbot
  
  Identity --> Postgres
  Catalog --> Postgres
  Catalog --> Rabbit
  Chatbot --> Redis
  Chatbot --> Identity
  Chatbot --> Catalog
  
  External["Servicios Externos IA"]
  Catalog -->|HTTP| HF["🤗 Hugging Face<br/>facebook/bart-large-mnli"]
  Chatbot -->|HTTP| Gemini["🔵 Google Gemini"]
  Chatbot -->|HTTP| Groq["⚡ Groq Cloud"]
  Chatbot -->|HTTP| OpenRouter["🤖 OpenRouter"]
  
  HF --> External
  Gemini --> External
  Groq --> External
  OpenRouter --> External
  
  style AzureRegion fill:#0078d4,stroke:#004578,color:#fff
  style Docker fill:#2496ed,stroke:#1b5c8c,color:#fff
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

## 7. Docker Architecture

```mermaid
flowchart TB
  subgraph Compose["docker-compose.yml"]
    subgraph Services["Microservicios (puertos públicos)"]
      Frontend["frontend:4173<br/>Nginx + React (dist)"]
      Identity["identity-service:5132<br/>.NET 10.0"]
      Catalog["catalog-service:3002<br/>Node.js 18"]
      Chatbot["chatbot-service:3003<br/>Node.js 20"]
    end
    
    subgraph Databases["Bases de Datos (puertos internos)"]
      Postgres["postgres:5432<br/>PostgreSQL 16 Alpine"]
      Redis["redis:6379<br/>Redis 7 Alpine"]
      Rabbit["rabbitmq:5672,15672<br/>RabbitMQ 3 Management Alpine"]
    end
  end
  
  Frontend -.->|depends_on| Identity
  Frontend -.->|depends_on| Catalog
  Frontend -.->|depends_on| Chatbot
  
  Identity -->|healthcheck| Postgres
  Catalog -->|healthcheck| Postgres
  Catalog -->|connect| Rabbit
  Chatbot -->|connect| Redis
  Chatbot -->|introspect token| Identity
  Chatbot -->|fetch context| Catalog
  
  Frontend -->|API calls| Identity
  Frontend -->|API calls| Catalog
  Frontend -->|API calls| Chatbot
  
  Catalog -->|IA requests| HF["🤗 Hugging Face API"]
  Chatbot -->|IA requests| GeminiAPI["🔵 Gemini API"]
  Chatbot -->|IA requests| GroqAPI["⚡ Groq API"]
  Chatbot -->|IA requests| OpenRouterAPI["🤖 OpenRouter API"]
  
  Volumes["Docker Volumes"]
  Postgres -.->|postgres_data| Volumes
  Redis -.->|redis_data| Volumes
  
  style Services fill:#2496ed,stroke:#0078d4,color:#fff
  style Databases fill:#336791,stroke:#1b5c8c,color:#fff
  style Compose fill:#434343,stroke:#000,color:#fff
```

### Orquestación

```
docker compose up -d --build

├─ postgres:16-alpine
│  └─ volumes: postgres_data:/var/lib/postgresql/data
│
├─ redis:7-alpine
│  └─ healthcheck: redis-cli ping
│
├─ rabbitmq:3-management-alpine
│  └─ ports: 5672 (amqp), 15672 (management UI)
│
├─ identity-service (build from Dockerfile)
│  ├─ depends_on: [postgres]
│  └─ ports: 5132:5132
│
├─ catalog-service (build from Dockerfile)
│  ├─ depends_on: [postgres, identity-service, rabbitmq]
│  └─ ports: 3002:3002
│
├─ chatbot-service (build from Dockerfile)
│  ├─ depends_on: [redis, identity-service, catalog-service]
│  └─ ports: 3003:3003
│
└─ frontend (build from Dockerfile)
   ├─ depends_on: [identity-service, catalog-service, chatbot-service]
   └─ ports: 4173:80 (Nginx)
```

---

## 8. Azure Deployment Architecture

```mermaid
flowchart TB
  LocalMachine["💻 Máquina Local<br/>PowerShell"]
  
  Script["azure/deploy-azure-vm.ps1<br/>📜 Script Automatizado"]
  
  AzureCLI["az CLI<br/>Autenticación"]
  
  subgraph AzureSubscription["☁️ Azure Subscription"]
    RG["Resource Group<br/>rg-biblioteca-demo-eastus2"]
    
    subgraph Network["Networking"]
      NSG["Network Security Group<br/>Puertos: 4173,5132,3002,3003,15672"]
      PublicIP["Public IP Address<br/>172.202.25.203"]
    end
    
    subgraph Compute["Compute"]
      VM["Ubuntu 22.04 VM<br/>Standard_B2s<br/>1 vCPU, 2GB RAM"]
      
      subgraph VMStorage["VM Storage"]
        OSDisk["OS Disk<br/>30 GB"]
      end
    end
  end
  
  LocalMachine --> Script
  Script --> AzureCLI
  AzureCLI --> AzureSubscription
  AzureSubscription --> Network
  AzureSubscription --> Compute
  
  subgraph CloudInit["cloud-init (Provisioning)"]
    UserData["user-data script<br/>- curl install<br/>- Docker install<br/>- docker-compose install"]
  end
  
  VM -.->|user-data| UserData
  
  subgraph VMServices["📦 Servicios en VM"]
    DockerEngine["Docker Engine"]
    DockerCompose["Docker Compose"]
    ProjectCode["Código del Proyecto"]
    EnvFile[".env (producción)"]
  end
  
  VM --> DockerEngine
  DockerEngine --> DockerCompose
  DockerCompose --> ProjectCode
  ProjectCode --> EnvFile
  
  subgraph Stack["🐳 Stack en Ejecución"]
    FrontendProd["Frontend:4173"]
    IdentityProd["Identity:5132"]
    CatalogProd["Catalog:3002"]
    ChatbotProd["Chatbot:3003"]
    
    PostgresProd["PostgreSQL:5432"]
    RedisProd["Redis:6379"]
    RabbitProd["RabbitMQ:5672"]
  end
  
  DockerCompose --> Stack
  PublicIP --> FrontendProd
  
  InternetUsers["🌍 Usuarios en Internet"]
  InternetUsers -->|HTTP:4173| PublicIP
  InternetUsers -->|Acceso público| FrontendProd
  
  style LocalMachine fill:#444,stroke:#000,color:#fff
  style AzureSubscription fill:#0078d4,stroke:#004578,color:#fff
  style Stack fill:#2496ed,stroke:#0078d4,color:#fff
```

### Flujo de Deployment

```
1. Local PowerShell ejecuta script
   ↓
2. Az CLI autentica con Azure
   ↓
3. Crea Resource Group
   ↓
4. Crea VM con cloud-init
   ↓
5. Abre Network Security Group ports
   ↓
6. Genera .env con URLs públicas
   ↓
7. SSH/SCP: copia proyecto a VM
   ↓
8. SSH: ejecuta docker compose up
   ↓
9. Stack completo corriendo en nube
   ↓
10. Acceso público en http://172.202.25.203:4173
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
**IP Pública**: `172.202.25.203`
