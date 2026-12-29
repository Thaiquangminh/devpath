# Setup and running

## Requirements

| Way of running | You need |
|---|---|
| Just using it | Docker Desktop |
| Editing code | .NET SDK 8 or later (with runtime 8), Node 22.18 or later, Docker (for PostgreSQL) |

## 1. Just using it

    docker compose --profile full up --build

Open http://localhost:8080, register an account, then give it administrator rights as below.

### Granting administrator rights
The app never grants rights to anyone, not even the first registrant, and no API can change them. The only way is to edit the `is_admin` column in the database:

    docker compose exec db psql -U devpath -d devpath -c "UPDATE users SET is_admin = true WHERE username = 'ten-dang-nhap'"

Set it to `false` to revoke. It applies on the next request without signing in again; reload the page to update the interface.

## 2. Editing code

    docker compose up -d db                      # PostgreSQL on port 5433
    cd backend/src/DevPath.Api && dotnet run         # API at http://localhost:5080
    cd frontend && npm install && npm run dev    # open http://localhost:5173

Tables are created automatically. Lessons in `content/` are loaded only when the database **has no lessons**; after that, add topics by zipping the folder and uploading it on the Bài học page. `content/english/` is re-read on every server start.

Without Docker: create a database and edit `ConnectionStrings:Default` in `backend/src/DevPath.Api/appsettings.json`.

    CREATE USER devpath PASSWORD 'devpath';
    CREATE DATABASE devpath OWNER devpath;

## 3. Configuration

Set with environment variables (`__` instead of `:`) or in `backend/src/DevPath.Api/appsettings.Local.json` (not committed, and **takes precedence over** environment variables).

| Key | Default | Purpose |
|---|---|---|
| `ConnectionStrings__Default` | localhost:5433 | PostgreSQL connection |
| `ContentDir` | `../../content` | lesson folder |
| `Urls` | `http://localhost:5080` | listen address |
| `Anthropic__ApiKey`, `Anthropic__Model` | empty, `claude-haiku-5-5` | Claude assistant |
| `Gemini__ApiKey`, `Gemini__Model` | empty, `gemini-3.5-flash-lite` | used when there is no Anthropic key |
| `Anthropic__PerHour` | 60 | AI requests per hour per user (also applies to Gemini) |
| `Anthropic__PerDay` | 500 | AI requests per day for the **whole server**, all accounts together; 0 means unlimited. Counted in memory, so a restart resets it |
| `Auth__AllowRegister` | `true` | `false`: no new accounts (the first person can still register) |
| `Email__Host`, `Email__Port`, `Email__StartTls` | empty, 587, `true` | SMTP server; an empty `Host` turns off email verification and password reset |
| `Email__User`, `Email__Password`, `Email__From` | empty, empty, `Miu <miu@localhost>` | SMTP account and sender |
| `Email__PublicUrl` | `http://localhost:5173` | web address used to build links in emails; **must be changed** when deploying |
| `ASPNETCORE_FORWARDEDHEADERS_ENABLED` | off | set `true` behind a reverse proxy |

Example `appsettings.Local.json`: `{ "Gemini": { "ApiKey": "..." } }`. With Docker, set `ANTHROPIC_API_KEY`, `GEMINI_API_KEY`, `AI_PER_DAY`, `ALLOW_REGISTER` in a `.env` file next to `docker-compose.yml`.

### Sending email

Local testing: `docker compose --profile mail up -d mail` starts the Mailpit test inbox; then set `"Email": { "Host": "localhost", "Port": 1025, "StartTls": false }` in `appsettings.Local.json`. Every mail the app sends appears at http://localhost:8025 and goes nowhere else. The Docker setup (`--profile full`) is already wired to it.

Real sending: use any provider's SMTP, port 587 with STARTTLS (port 465 does not work). For Gmail: enable two-step verification, create an "app password", then set in `.env` next to `docker-compose.yml`:

    SMTP_HOST=smtp.gmail.com
    SMTP_PORT=587
    SMTP_STARTTLS=true
    SMTP_USER=ten@gmail.com
    SMTP_PASSWORD=mat-khau-ung-dung
    SMTP_FROM=Miu <ten@gmail.com>
    PUBLIC_URL=https://dia-chi-web-cua-ban

Failed sends are retried 3 times and logged by the server.

## 4. Deploying

1. Use the `Dockerfile` (web and API together) and a PostgreSQL. Set `Urls=http://0.0.0.0:8080` and `ConnectionStrings__Default`. The image does not include `content/`: mount that folder and set `ContentDir`, otherwise the English section has no content.
2. Put it behind an HTTPS proxy and set `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true`. Without it the cookie lacks the `Secure` flag, there is no HSTS and the login limit is shared by everyone. Do not enable it without a proxy.
   The proxy must pass WebSocket on `/api/live` and keep `Host` unchanged (with the port if not 443), otherwise messages do not arrive live. Caddy does this out of the box; with nginx:

       location / {
           proxy_pass http://127.0.0.1:8080;
           proxy_http_version 1.1;
           proxy_set_header Host $http_host;
           proxy_set_header X-Forwarded-For $remote_addr;
           proxy_set_header X-Forwarded-Proto $scheme;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection $connection_upgrade;   # map $http_upgrade $connection_upgrade { default upgrade; '' close; }
       }
3. Register your account, then [grant it administrator rights](#granting-administrator-rights).
4. Once everyone has registered, set `Auth__AllowRegister=false`. If you keep registration open, keep `Anthropic__PerDay` at a level you can afford and also set a spending limit at the AI provider.
5. Read [review.md](review.md) for the remaining limitations.

The server sends security headers itself (CSP, `nosniff`, framing blocked). CSP only allows the site's own code: to embed scripts, images or fonts from elsewhere, edit `backend/src/DevPath.Api/Extensions/SecurityHeadersExtensions.cs`.

### Upgrading from an older version

Just run the new version: on first start it adds columns and converts question ids in test history to the new scheme; old scores are kept. Back up first:

    docker compose exec db pg_dump -U devpath -Fc devpath > devpath.dump

After upgrading, do not run the old version against the same database: it does not understand the new question ids, so "wrong answers" would be off.

## 5. Tests

    cd backend && dotnet test                                     # everything
    cd backend && dotnet test tests/DevPath.UnitTests             # no database needed, a few seconds
    cd backend && dotnet test tests/DevPath.IntegrationTests      # real API calls, about 15 seconds
    cd frontend && npm test                                       # dictation grading, drafts, cache, highlighting, TOEIC, folder dependency rules
    cd frontend && npx tsc --noEmit && npx vite build             # types and production build

For a known, unfixed bug write a test with `[KnownBug("code")]`: it is skipped unless you run `DEVPATH_KNOWN_BUGS=1 dotnet test`. There is none at the moment.

Integration tests start a temporary PostgreSQL with Docker and remove it afterwards; they do not touch your database or call a real AI. Without Docker they skip themselves, or set `DEVPATH_TEST_DB` to a separate database (its name must contain `test`; **it will be wiped**).

## Common problems

| Symptom | Cause |
|---|---|
| Backend cannot connect to port 5433 | `docker compose up -d db` has not been run |
| Edited a file in `content/` but the lesson did not change | programming lessons live in the database: upload again on the Bài học page |
| A curl write returns 400 "Yêu cầu không hợp lệ" | missing header `X-DevPath: 1` |
| The ask-AI button says not enabled (503) | no key set, or the backend was not restarted |
| Login says "Sai mật khẩu quá nhiều lần" | 10 wrong attempts in 15 minutes; wait 15 minutes or restart the backend |
| No register button on the login screen | `Auth__AllowRegister` is `false` |
| Microphone does not work | needs Chrome, Edge or Safari, on HTTPS or localhost |

Start over: `docker compose down -v` (**deletes all** accounts, progress and uploaded lessons).
