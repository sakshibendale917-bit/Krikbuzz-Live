# Krikbuzz Live — Run and Test Guide

## 1. Windows setup (PowerShell)
Run commands from the folder that contains `requirements.txt` and the `app` folder:

```powershell
cd C:\Users\cheta\Downloads\Krikbuzz_Live_Round2_Project-1\krikbuzz_live
..\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

If your virtual environment is in the parent folder, the activation command above is correct. If it is already active, do not activate it again.

## 2. Automated checks

```powershell
python -m pip check
python -m compileall app
python -m unittest discover -s tests -v
```

## 3. Start the server

```powershell
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Keep the terminal open. Browse to:

- http://127.0.0.1:8000 — website
- http://127.0.0.1:8000/api/health — health check
- http://127.0.0.1:8000/docs — interactive API documentation

## 4. Feature checks

- Sign up and sign in with a test account.
- Confirm the scoreboard updates while the simulator is running.
- Ask Match Insight about score, wickets, overs, run rate, batting players, latest bowler, top scorer, fours, sixes and extras.
- Send a chat message while signed in; check it appears once.
- Submit a prediction for the next over and check the leaderboard.
- Check browser developer tools for WebSocket connection status.

## Notes

- This project uses a simulated match feed, not verified real-world live cricket data.
- AI commentary uses a deterministic local fallback unless `GEMINI_API_KEY` is configured.
- The demo match generates sample player names and deliveries. Batting insight reports players found in saved ball records; the app does not currently track striker/non-striker ends as a full cricket scorebook would.
- Set a strong `APP_SECRET` and secure admin credentials before deployment. Do not use the development secret in production.
