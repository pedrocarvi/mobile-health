from dotenv import load_dotenv
load_dotenv()

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from models import HealthDataRequest, AnalysisResponse
from services.claude import analyze_health_data

app = FastAPI(title="HealthKit AI Backend", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post("/analyze", response_model=AnalysisResponse)
async def analyze(data: HealthDataRequest):
    if all(v is None for v in [data.steps, data.calories, data.sleep_hours, data.heart_rate]):
        raise HTTPException(status_code=400, detail="Se requiere al menos un dato de salud")

    try:
        return await analyze_health_data(data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error al analizar datos: {str(e)}")
