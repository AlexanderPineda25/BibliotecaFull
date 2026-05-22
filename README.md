# Biblioteca U - Microservicios, IA y Redis Streams

Biblioteca U es una aplicacion distribuida para gestion de biblioteca universitaria. Incluye frontend React, autenticacion con .NET, catalogo Node.js, PostgreSQL, RabbitMQ, un nuevo microservicio de chatbot IA y Redis Streams como broker gratuito para eventos conversacionales.

## Componentes

| Componente | Tecnologia | Puerto | Responsabilidad |
| --- | --- | ---: | --- |
| Frontend | React, Vite, Tailwind, Nginx | 4173 | UI, login, catalogo, admin y ventana de chatbot |
| identity-service | .NET Web API | 5132 | Registro, login, JWT, roles y permisos |
| catalog-service | Node.js, Express, Sequelize | 3002 | CRUD de libros, recomendador IA y eventos RabbitMQ |
| chatbot-service | Node.js, Express | 3003 | Chatbot IA con Gemini, Groq y OpenRouter |
| PostgreSQL | postgres:16-alpine | 5432 | Libros, usuarios, roles y permisos |
| RabbitMQ | rabbitmq:3-management-alpine | 5672, 15672 | Eventos del catalogo |
| Redis Streams | redis:7-alpine | 6379 | Eventos del chatbot |

Redis Streams fue elegido para el requisito de mensajeria porque es open-source, gratuito en local y funciona sin depender de servicios cloud pagos.

## Documentacion clave

- Entrega completa con los 11 puntos solicitados: [ENTREGA_CHATBOT_IA.md](ENTREGA_CHATBOT_IA.md)
- Guia detallada de Azure: [GUIA_DESPLIEGUE_AZURE.md](GUIA_DESPLIEGUE_AZURE.md)
- Script y notas de Azure: [azure/README.md](azure/README.md)
- Microservicios: [biblioteca-microservicios/README.md](biblioteca-microservicios/README.md)
- Frontend: [Biblioteca-Frontend/README.md](Biblioteca-Frontend/README.md)

## Ejecucion local con Docker

1. Copia la plantilla de entorno:

   ```powershell
   Copy-Item .env.example .env
   ```

2. Edita `.env` y configura tus claves reales:

   ```env
   HF_API_TOKEN=replace_with_your_huggingface_token
   GEMINI_API_KEY=replace_with_your_gemini_key
   GROQ_API_KEY=replace_with_your_groq_key
   OPENROUTER_API_KEY=replace_with_your_openrouter_key
   CHATBOT_PROVIDER=gemini
   ```

   `CHATBOT_PROVIDER` puede ser `gemini`, `groq`, `openrouter` o quedar vacio para prioridad automatica. El chatbot siempre intenta fallback al siguiente proveedor configurado.

3. Levanta todo:

   ```powershell
   docker compose --env-file .env up -d --build
   ```

4. Verifica contenedores:

   ```powershell
   docker compose ps
   ```

5. Abre la aplicacion:

   ```text
   http://localhost:4173
   ```

Credenciales iniciales:

```text
Usuario: admin
Password: admin
```

## URLs locales

- Frontend: `http://localhost:4173`
- Swagger Identity: `http://localhost:5132/swagger`
- Catalog health: `http://localhost:3002/api/catalog/health`
- Chatbot health: `http://localhost:3003/api/chatbot/health`
- RabbitMQ Management: `http://localhost:15672` con `guest` / `guest`
- Redis CLI:

  ```powershell
  docker compose exec -T redis redis-cli XLEN chatbot_events
  ```

## Probar el chatbot

1. Inicia sesion en el frontend.
2. Abre el boton flotante de chat en la esquina inferior derecha.
3. Pregunta, por ejemplo:

   ```text
   Recomiendame un libro disponible sobre arquitectura de software.
   ```

4. El widget mostrara la respuesta y el proveedor/modelo usado.
5. Revisa los eventos:

   ```powershell
   docker compose logs --tail=120 chatbot-service
   docker compose exec -T redis redis-cli XLEN chatbot_events
   ```

## Ejecutar servicios en modo desarrollo

Levanta dependencias compartidas:

```powershell
docker compose up -d postgres rabbitmq redis identity-service
```

Catalogo:

```powershell
cd biblioteca-microservicios/catalog-service
npm install
$env:PORT="3002"
$env:DB_HOST="localhost"
$env:DB_PORT="5432"
$env:DB_NAME="catalog_db"
$env:DB_USER="postgres"
$env:DB_PASSWORD="postgres123"
$env:AUTH_SERVICE_URL="http://localhost:5132"
$env:RABBITMQ_URL="amqp://guest:guest@localhost:5672"
npm run dev
```

Chatbot:

```powershell
cd biblioteca-microservicios/chatbot-service
npm install
$env:PORT="3003"
$env:AUTH_SERVICE_URL="http://localhost:5132"
$env:CATALOG_SERVICE_URL="http://localhost:3002"
$env:REDIS_URL="redis://localhost:6379"
npm run dev
```

Frontend:

```powershell
cd Biblioteca-Frontend
npm install
$env:VITE_AUTH_SERVICE_URL="http://localhost:5132"
$env:VITE_CATALOG_SERVICE_URL="http://localhost:3002"
$env:VITE_CHATBOT_SERVICE_URL="http://localhost:3003"
npm run dev
```

## Despliegue en Azure VM

1. Inicia sesion:

   ```powershell
   az login
   ```

2. Asegura que `.env` contiene las claves IA.

3. Ejecuta:

   ```powershell
   .\azure\deploy-azure-vm.ps1 `
     -ResourceGroup "rg-biblioteca-demo" `
     -Location "centralus" `
     -VmName "vm-biblioteca-demo" `
     -VmSize "Standard_B2s"
   ```

El script crea la VM, abre los puertos `4173`, `3002`, `3003`, `5132` y `15672`, genera un `.env` con la IP publica y levanta Docker Compose en la VM.

Nota: Redis Streams es gratis como software. La VM de Azure puede consumir creditos o generar costo segun tu suscripcion.

## Verificacion realizada

Se verifico:

- `npm run lint` en frontend.
- `npm run build` en frontend.
- `npm audit --audit-level=high` en frontend y chatbot.
- `docker compose config --quiet`.
- `docker compose build chatbot-service frontend catalog-service`.
- `GET /api/chatbot/health`.
- `POST /api/chatbot/messages` con usuario autenticado.
- Redis Streams con eventos publicados en `chatbot_events`.
