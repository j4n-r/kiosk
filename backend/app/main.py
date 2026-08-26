from fastapi import FastAPI

app = FastAPI(title="Kiosk API")


@app.get("/api/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/content")
def content() -> dict[str, object]:
    return {
        "location": "Community Hub",
        "welcome": "Welcome!",
        "announcements": [
            {
                "title": "Today's schedule",
                "body": "Open workspace from 09:00 to 17:00.",
            },
            {
                "title": "Need a hand?",
                "body": "Visit the welcome desk near the main entrance.",
            },
            {
                "title": "Next event",
                "body": "Project showcase at 15:30 in the atrium.",
            },
        ],
    }
