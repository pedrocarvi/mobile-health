import json
import re
import anthropic
from models import HealthDataRequest, AnalysisResponse

client = anthropic.Anthropic()

SYSTEM_PROMPT = """Eres un asistente de salud y bienestar. Analizas datos de salud de usuarios y generas recomendaciones personalizadas, prácticas y positivas.

IMPORTANTE:
- No eres médico. Nunca hagas diagnósticos ni reemplaces consultas médicas.
- Tus recomendaciones deben ser accionables, específicas y motivadoras.
- Usa un tono amigable y alentador.
- Si algún dato parece preocupante, sugiere consultar un profesional de salud.

Responde SIEMPRE en JSON con esta estructura exacta:
{
  "summary": "Resumen de 2-3 oraciones del estado general de salud del período",
  "recommendations": [
    {
      "category": "actividad|sueño|nutricion|signos_vitales",
      "message": "Recomendación específica y accionable",
      "priority": "high|medium|low"
    }
  ]
}

Incluye entre 3 y 6 recomendaciones priorizadas por impacto en la salud."""


def build_user_message(data: HealthDataRequest) -> str:
    lines = [f"Período de análisis: {data.period}\n"]

    if data.steps is not None:
        lines.append(f"- Pasos diarios promedio: {int(data.steps):,}")
    if data.calories is not None:
        lines.append(f"- Calorías activas quemadas (promedio diario): {int(data.calories)} kcal")
    if data.sleep_hours is not None:
        lines.append(f"- Horas de sueño promedio: {data.sleep_hours:.1f} horas")
    if data.heart_rate is not None:
        lines.append(f"- Frecuencia cardíaca en reposo (promedio): {int(data.heart_rate)} bpm")
    if data.weight is not None:
        lines.append(f"- Peso: {data.weight:.1f} kg")
    if data.blood_oxygen is not None:
        lines.append(f"- SpO2 (saturación de oxígeno): {data.blood_oxygen:.1f}%")

    lines.append("\nAnalizá estos datos y generá recomendaciones personalizadas.")
    return "\n".join(lines)


async def analyze_health_data(data: HealthDataRequest) -> AnalysisResponse:
    message = client.messages.create(
        model="claude-sonnet-4-6",
        max_tokens=1024,
        system=SYSTEM_PROMPT,
        messages=[{"role": "user", "content": build_user_message(data)}],
    )

    text = message.content[0].text
    json_match = re.search(r"\{[\s\S]*\}", text)
    if not json_match:
        raise ValueError("Claude no devolvió JSON válido")

    parsed = json.loads(json_match.group())
    return AnalysisResponse(**parsed)
