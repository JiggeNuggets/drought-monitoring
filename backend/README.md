# AgriVision Backend

FastAPI backend for the AgriVision farmer mobile app.

The backend classifies uploaded soil media as:

- Dry Soil
- Moderate Soil
- Wet Soil

It uses the MobileNetV2 classifier when available and falls back to OpenCV rule-based classification if the model cannot load.

This backend does not measure pH, NPK, nitrogen, phosphorus, potassium, exact soil moisture percentage, or exact drought level.

## Active Endpoints

- `GET /health`
- `GET /model-status`
- `POST /analyze-soil`
- `GET /records`
- `GET /uploads/{filename}`

## Run

```powershell
cd C:\Users\wapak\Downloads\drought-monitoring-system-v0\backend
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
py -3.11 -m uvicorn app.main:app --reload --port 8000
```

## Analyze Soil

`POST /analyze-soil`

Multipart fields:

- `farmer_name`
- `phone_number`
- `email_address`
- `field_location`
- `notification_preference`
- `file`

The Flutter farmer app sends `notification_preference=None` only.

## Scan Records

Successful analyses are saved to:

```text
backend/app/storage/analysis_records.json
```

Uploaded scan images are saved to:

```text
backend/app/storage/uploads/
```

`GET /records` returns saved scan records. Optional filters:

- `email_address`
- `phone_number`
