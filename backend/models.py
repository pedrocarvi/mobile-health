from pydantic import BaseModel
from typing import Optional, Literal
from enum import Enum


class HealthDataRequest(BaseModel):
    steps: Optional[float] = None
    calories: Optional[float] = None
    sleep_hours: Optional[float] = None
    heart_rate: Optional[float] = None
    weight: Optional[float] = None
    blood_oxygen: Optional[float] = None
    period: Optional[str] = "últimos 7 días"


class RecommendationCategory(str, Enum):
    activity = "actividad"
    sleep = "sueño"
    nutrition = "nutricion"
    vital_signs = "signos_vitales"


class Recommendation(BaseModel):
    category: str
    message: str
    priority: Literal["high", "medium", "low"]


class AnalysisResponse(BaseModel):
    summary: str
    recommendations: list[Recommendation]
