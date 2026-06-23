from fastapi import FastAPI, Depends, HTTPException, status, UploadFile, File, Request
from fastapi.staticfiles import StaticFiles
from sqlalchemy.orm import Session
import bcrypt
import models
from database import engine, get_db
from pydantic import BaseModel, ConfigDict
from typing import List, Optional
import shutil
import os
import uuid

# --- KHỞI TẠO BẢNG TỰ ĐỘNG ---
models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="Pharma Lookup API")

# --- CẤU HÌNH UPLOAD ẢNH ---
UPLOAD_DIR = "uploads"
if not os.path.exists(UPLOAD_DIR):
    os.makedirs(UPLOAD_DIR)
app.mount("/static", StaticFiles(directory=UPLOAD_DIR), name="static")

# --- SCHEMA DỮ LIỆU ---
class UserCreate(BaseModel):
    full_name: str
    email: str
    password: str

class UserLogin(BaseModel):
    email: str
    password: str

class MedicineSchema(BaseModel):
    id: int
    name: str
    ingredient: Optional[str]
    medicine_group: Optional[str]
    usage: Optional[str]
    side_effects: Optional[str]
    dosage: Optional[str]
    contraindications: Optional[str]
    manufacturer: Optional[str]
    image_url: Optional[str]
    model_config = ConfigDict(from_attributes=True)

class MedicineCreate(BaseModel):
    name: str
    ingredient: str
    medicine_group: str
    usage: str
    side_effects: str
    dosage: str
    contraindications: str
    manufacturer: str
    image_url: str

class SymptomCreate(BaseModel):
    symptom_name: str
    suggested_medicine: str
    instruction: str
    note: Optional[str] = None

class SymptomSchema(SymptomCreate):
    id: int
    model_config = ConfigDict(from_attributes=True)

class SearchHistoryCreate(BaseModel):
    user_id: int
    search_term: str
    search_type: str

class SearchHistorySchema(SearchHistoryCreate):
    id: int
    model_config = ConfigDict(from_attributes=True)

# --- HÀM BẢO MẬT ---
def get_password_hash(password: str) -> str:
    pwd_bytes = password[:72].encode('utf-8')
    return bcrypt.hashpw(pwd_bytes, bcrypt.gensalt()).decode('utf-8')

def verify_password(plain_password: str, hashed_password: str) -> bool:
    try:
        pwd_bytes = plain_password[:72].encode('utf-8')
        return bcrypt.checkpw(pwd_bytes, hashed_password.encode('utf-8'))
    except Exception:
        return False

# --- API ENDPOINTS ---

# 1. QUẢN LÝ NGƯỜI DÙNG
@app.get("/users/", response_model=List[dict])
def get_users(db: Session = Depends(get_db)):
    users = db.query(models.User).all()
    return [{"id": u.id, "full_name": u.full_name, "email": u.email, "role": getattr(u, 'role', 'user')} for u in users]

@app.delete("/users/{user_id}")
def delete_user(user_id: int, db: Session = Depends(get_db)):
    user = db.query(models.User).filter(models.User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="Không tìm thấy người dùng")
    db.delete(user)
    db.commit()
    return {"message": "Đã xóa người dùng"}

# 2. ĐĂNG KÝ & ĐĂNG NHẬP
@app.post("/register", status_code=status.HTTP_201_CREATED)
def register(user: UserCreate, db: Session = Depends(get_db)):
    if db.query(models.User).filter(models.User.email == user.email).first():
        raise HTTPException(status_code=400, detail="Email đã được đăng ký")
    hashed_pw = get_password_hash(user.password)
    new_user = models.User(full_name=user.full_name, email=user.email, hashed_password=hashed_pw)
    db.add(new_user)
    db.commit()
    return {"message": "Đăng ký thành công!"}

@app.post("/login")
def login(user: UserLogin, db: Session = Depends(get_db)):
    db_user = db.query(models.User).filter(models.User.email == user.email).first()
    if not db_user or not verify_password(user.password, db_user.hashed_password):
        raise HTTPException(status_code=401, detail="Email hoặc mật khẩu không chính xác")
    role = getattr(db_user, 'role', 'admin' if "admin" in db_user.email.lower() else 'user')
    return {"message": "Đăng nhập thành công!", "user_id": db_user.id, "full_name": db_user.full_name, "role": role}

# 3. THUỐC & TRIỆU CHỨNG
@app.get("/medicines/", response_model=List[MedicineSchema])
def get_medicines(q: Optional[str] = None, skip: int = 0, limit: int = 20, db: Session = Depends(get_db)):
    query = db.query(models.Medicine)
    if q:
        query = query.filter(models.Medicine.name.ilike(f"%{q}%"))
    return query.offset(skip).limit(limit).all()

@app.post("/medicines/", status_code=status.HTTP_201_CREATED)
def create_medicine(med: MedicineCreate, db: Session = Depends(get_db)):
    new_med = models.Medicine(**med.model_dump())
    db.add(new_med)
    db.commit()
    db.refresh(new_med)
    return {"message": "Đã thêm thuốc thành công", "medicine_id": new_med.id}

@app.delete("/medicines/{medicine_id}")
def delete_medicine(medicine_id: int, db: Session = Depends(get_db)):
    db_med = db.query(models.Medicine).filter(models.Medicine.id == medicine_id).first()
    if not db_med:
        raise HTTPException(status_code=404, detail="Không tìm thấy thuốc")
    db.delete(db_med)
    db.commit()
    return {"message": "Đã xóa thuốc thành công"}

@app.get("/symptoms/", response_model=List[SymptomSchema])
def get_symptoms(q: Optional[str] = None, db: Session = Depends(get_db)):
    query = db.query(models.Symptom)
    if q:
        query = query.filter(models.Symptom.symptom_name.ilike(f"%{q}%"))
    return query.all()

@app.post("/symptoms/", status_code=status.HTTP_201_CREATED)
def create_symptom(symptom: SymptomCreate, db: Session = Depends(get_db)):
    new_symptom = models.Symptom(**symptom.model_dump())
    db.add(new_symptom)
    db.commit()
    db.refresh(new_symptom)
    return {"message": "Đã thêm triệu chứng thành công", "id": new_symptom.id}

@app.delete("/symptoms/{symptom_id}")
def delete_symptom(symptom_id: int, db: Session = Depends(get_db)):
    db_symptom = db.query(models.Symptom).filter(models.Symptom.id == symptom_id).first()
    if not db_symptom:
        raise HTTPException(status_code=404, detail="Không tìm thấy triệu chứng")
    db.delete(db_symptom)
    db.commit()
    return {"message": "Đã xóa triệu chứng thành công"}

# 4. LỊCH SỬ TRA CỨU
@app.post("/search-history/", status_code=status.HTTP_201_CREATED)
def add_history(history: SearchHistoryCreate, db: Session = Depends(get_db)):
    try:
        new_history = models.SearchHistory(**history.model_dump())
        db.add(new_history)
        db.commit()
        return {"message": "Đã lưu lịch sử"}
    except Exception:
        raise HTTPException(status_code=500, detail="Lỗi lưu lịch sử")

@app.get("/search-history/{user_id}", response_model=List[SearchHistorySchema])
def get_history(user_id: int, db: Session = Depends(get_db)):
    return db.query(models.SearchHistory).filter(models.SearchHistory.user_id == user_id).all()

# 5. UPLOAD ẢNH
@app.post("/upload-image/")
async def upload_image(request: Request, file: UploadFile = File(...)):
    file_ext = os.path.splitext(file.filename)[1]
    unique_filename = f"{uuid.uuid4()}{file_ext}"
    file_path = os.path.join(UPLOAD_DIR, unique_filename)
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    base_url = f"{request.url.scheme}://{request.client.host}:8000"
    return {"file_url": f"{base_url}/static/{unique_filename}"}

# 6. THỐNG KÊ (BỔ SUNG)
@app.get("/stats/")
def get_stats(db: Session = Depends(get_db)):
    return {
        "total_medicines": db.query(models.Medicine).count(),
        "total_symptoms": db.query(models.Symptom).count(),
        "total_users": db.query(models.User).count()
    }