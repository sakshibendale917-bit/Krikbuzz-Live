# Krikbuzz Live — India AI Open Round 2

A runnable, mobile-first real-time cricket match centre built with **Python FastAPI, SQLite, WebSockets and vanilla HTML/CSS/JavaScript**.

## Implemented
- Fan signup/login with signed bearer tokens; fan/admin roles enforced server-side.
- Live demo match (`id=demo`) and persistent ball-by-ball simulator (one delivery every 3 seconds by default).
- Stored, increasing ball sequence numbers; live WebSocket broadcast and reconnect replay using `since`.
- Scoreboard: runs, wickets, legal-ball overs, run rate and recent deliveries.
- One prediction per fan per innings/over; allowed buckets `0-5`, `6-10`, `11+`; leaderboard endpoint.
- Per-match fan chat, 5 messages per 10 seconds per user, basic moderation with HTTP 422.
- AI commentary for every ball. Gemini is optional; deterministic factual commentary fallback works without an API key.
- “Ask the match” answers are generated from stored match data and explicitly declines unsupported questions.
- Admin-only simulator endpoint; API health endpoint.
- Responsive mobile UI, loading/empty/error feedback and keyboard-friendly controls.

## Run locally (Windows PowerShell)
1. Install Python 3.11+.
2. Open this folder in VS Code terminal.
3. Create environment and install:
   ```powershell
   py -m venv .venv
   .\\.venv\\Scripts\\Activate.ps1
   pip install -r requirements.txt
   ```
4. Copy `.env.example` to `.env` and set a long `APP_SECRET`. To use Gemini commentary, add `GEMINI_API_KEY`. The app works without it.
5. Start:
   ```powershell
   python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
   ```
6. Open http://127.0.0.1:8000

The database `krikbuzz.db` is created automatically. The `demo` match starts generating a ball every 3 seconds. You can also double-click `run_windows.bat` from File Explorer to launch the app on Windows.

## Run checks before demo
```powershell
python -m pip check
python -m compileall app tests
python -m unittest discover -s tests -v
```
See [TESTING.md](TESTING.md) for the complete test checklist and sample API checks.

## API contract
- `GET /api/health` → `{"status":"ok"}`
- `POST /api/auth/signup` → `{email,password,name}`; returns `{token,user}`
- `POST /api/auth/login` → `{email,password}`; returns `{token,user}`
- `GET /api/matches`
- `GET /api/matches/{id}`
- `GET /api/matches/{id}/balls?since=<seq>` → every later ball in sequence order
- `WS /ws?matchId=<id>&since=<seq>` → replay missed balls then live `{"type":"ball","seq":n,...}` messages
- `POST /api/matches/{id}/predictions` → `{innings,over,bucket}`
- `GET /api/matches/{id}/leaderboard`
- `POST /api/matches/{id}/chat` → `{text}`
- `POST /api/matches/{id}/ask` → `{question}` returns `{answer}`; public match facts do not require login
- `POST /api/matches/{id}/simulate` → `{balls}`; admin only

## Deployment (Render)
1. Push this folder to a **public GitHub repository**.
2. In Render, create **New → Web Service**, connect the repo.
3. Build command: `pip install -r requirements.txt`
4. Start command: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
5. Add environment variables: `APP_SECRET` (long random value), `DATABASE_PATH=/var/data/krikbuzz.db`, `SIMULATOR_INTERVAL_SECONDS=3`. Optional: `GEMINI_API_KEY`, `GEMINI_MODEL`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `ADMIN_NAME`. If admin credentials are configured on first startup, an admin account is seeded.
6. Attach a Render persistent disk mounted at `/var/data` so SQLite survives restarts. A free ephemeral filesystem can lose the database on redeploy.
7. Deploy, then check `https://YOUR-SERVICE.onrender.com/api/health` and open the root page.

## Important demo notes / production hardening
- The included simulator is a demo data source, not a licensed live cricket score provider. It creates a continuously running sample match.
- Set a strong `APP_SECRET`; never commit `.env` or real API keys.
- For production, add HTTPS-only secure cookies or refresh-token rotation, stronger moderation provider, database migrations, automated tests, observability, and multi-worker WebSocket pub/sub (Redis) before scaling horizontally.
- The simulator is process-local; deploy one web instance for the demo unless you move simulation and broadcast to a dedicated worker/pub-sub.
