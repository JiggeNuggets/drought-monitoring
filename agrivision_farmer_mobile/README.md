# AgriVision Farmer Mobile

Flutter mobile app for farmers.

Features:

- Register and login with local farmer profile data
- Take a soil photo or choose one from gallery
- Send the soil photo to the FastAPI `/analyze-soil` endpoint
- Show Dry, Moderate, or Wet visible soil condition
- Show confidence, recommendation, and insight
- Save scan history locally with date and time from actual scans

The backend URL is configurable in the Profile screen or with:

```powershell
flutter build apk --debug --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

This app has no admin UI, field officer UI, Gmail, SMS, notifications, or dummy farmer records.
