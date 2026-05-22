# Resumen del proyecto y tecnologias

Biblioteca U es un sistema distribuido para gestionar un catalogo bibliografico universitario con autenticacion, roles, recomendacion IA, chatbot conversacional y mensajeria asincrona.

## Objetivo

Construir una aplicacion completa de microservicios que permita:

- Registrar e iniciar sesion con JWT.
- Consultar libros con filtros.
- Administrar libros desde roles autorizados.
- Recomendar libros con IA.
- Conversar con un chatbot IA desde el frontend.
- Publicar eventos asincronos con RabbitMQ y Redis Streams.
- Ejecutar todo localmente o en Azure VM con Docker Compose.

## Arquitectura resumida

```mermaid
flowchart LR
  Frontend["React Frontend"] --> Identity["Identity Service .NET"]
  Frontend --> Catalog["Catalog Service Node"]
  Frontend --> Chatbot["Chatbot Service Node"]
  Identity --> Postgres["PostgreSQL"]
  Catalog --> Postgres
  Catalog --> RabbitMQ["RabbitMQ"]
  Catalog --> HF["Hugging Face"]
  Chatbot --> Identity
  Chatbot --> Catalog
  Chatbot --> Redis["Redis Streams"]
  Chatbot --> Gemini["Gemini"]
  Chatbot --> Groq["Groq"]
  Chatbot --> OpenRouter["OpenRouter"]
```

## Tecnologias

### Frontend

- React 19.
- Vite.
- Tailwind CSS.
- React Router.
- Axios.
- Lucide React para iconos del widget del chatbot.
- Nginx para servir la build en Docker.

### Identity Service

- .NET Web API.
- JWT para autenticacion stateless.
- Arquitectura por capas.
- PostgreSQL como almacenamiento de usuarios, roles y permisos.

### Catalog Service

- Node.js y Express.
- Sequelize con PostgreSQL.
- `express-validator`.
- Recomendador IA con Hugging Face.
- Explicacion conversacional opcional con Gemini, Groq u OpenRouter.
- Eventos `book.created` y `book.recommended` publicados en RabbitMQ.

### Chatbot Service

- Node.js y Express.
- Endpoint `POST /api/chatbot/messages`.
- Validacion de JWT mediante introspeccion en Identity Service.
- Consulta de contexto al Catalog Service para responder sobre libros reales.
- Router de proveedores IA con fallback:
  - Gemini.
  - Groq.
  - OpenRouter.
  - Respuesta local si todos fallan.
- Eventos en Redis Streams:
  - `chat.message.received`.
  - `chat.message.completed`.
  - `chat.message.failed`.

### Mensajeria

- RabbitMQ se mantiene para eventos del catalogo.
- Redis Streams se agrega para el chatbot y cumple el requisito de usar una alternativa gratuita entre Azure Service Bus, Kafka y Redis Streams.

### Datos

- PostgreSQL conserva datos transaccionales: usuarios, roles, permisos y libros.
- Redis Streams conserva el log de eventos conversacionales.
- RabbitMQ procesa eventos del catalogo en tiempo real.

### DevOps

- Docker Compose orquesta todos los servicios.
- Health checks en PostgreSQL, RabbitMQ y Redis.
- Script de despliegue Azure en `azure/deploy-azure-vm.ps1`.
- `cloud-init` instala Docker en la VM.

## Flujo del chatbot

1. Usuario autenticado abre la ventana flotante del chatbot.
2. Frontend envia mensaje y JWT a `chatbot-service`.
3. Chatbot valida el token contra `identity-service`.
4. Publica `chat.message.received` en Redis Streams.
5. Consulta libros disponibles en `catalog-service`.
6. Construye prompt con contexto del catalogo.
7. Intenta Gemini, luego Groq, luego OpenRouter.
8. Publica `chat.message.completed` o `chat.message.failed`.
9. Devuelve respuesta al frontend.

## Resultado funcional

La solucion queda lista para demo con:

- `docker compose up -d --build`.
- Frontend en `http://localhost:4173`.
- Chatbot health en `http://localhost:3003/api/chatbot/health`.
- Redis Streams verificable con `docker compose exec -T redis redis-cli XLEN chatbot_events`.

La entrega completa con diagramas y guion esta en [ENTREGA_CHATBOT_IA.md](ENTREGA.md).
