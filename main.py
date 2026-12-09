from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI(title="Waseem Smart School API", version="0.1.0")

GRADES = [
    {"id": "g3", "name_ar": "الصف الثالث", "branch": None},
    {"id": "g6", "name_ar": "الصف السادس", "branch": None},
    {"id": "g9", "name_ar": "الصف التاسع", "branch": None},
    {"id": "g11_science", "name_ar": "الصف الحادي عشر", "branch": "علمي"},
]

class TutorMessage(BaseModel):
    student_id: str = Field(min_length=1, max_length=80)
    grade_id: str
    subject_id: str | None = None
    message: str = Field(min_length=1, max_length=6000)

@app.get("/health")
def health():
    return {"status": "ok", "service": "waseem-smart-school-api", "version": "0.1.0"}

@app.get("/api/v1/grades")
def grades():
    return GRADES

@app.post("/api/v1/tutor/messages")
def tutor_message(payload: TutorMessage):
    # MVP placeholder: deliberately does not pretend an AI model is connected.
    return {
        "status": "received",
        "message_ar": "تم استلام السؤال في الخادم التجريبي. لم يتم ربط نموذج الذكاء الاصطناعي بعد.",
        "echo": payload.message,
        "grounded_in_book": False,
    }
