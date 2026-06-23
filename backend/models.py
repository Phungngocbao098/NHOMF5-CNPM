from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey, func
from database import Base

class Medicine(Base):
    __tablename__ = "medicines"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(255), index=True, nullable=False)
    ingredient = Column(String(255))
    medicine_group = Column(String(255))
    usage = Column(Text)
    dosage = Column(String(255))
    contraindications = Column(Text)
    side_effects = Column(Text)
    manufacturer = Column(String(255))
    image_url = Column(String(255))

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String(255), nullable=False)
    email = Column(String(255), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    role = Column(String(50), default="user")

class Symptom(Base):
    __tablename__ = "symptoms"

    id = Column(Integer, primary_key=True, index=True)
    symptom_name = Column(String(255), index=True, nullable=False)
    suggested_medicine = Column(String(255), nullable=False)
    instruction = Column(Text, nullable=False)
    note = Column(Text)

# --- BỔ SUNG: BẢNG LƯU LỊCH SỬ TRA CỨU ---
class SearchHistory(Base):
    __tablename__ = "search_histories"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    search_term = Column(String(255), nullable=False)  # Tên thuốc hoặc tên triệu chứng
    search_type = Column(String(50), nullable=False)   # "medicine" hoặc "symptom"
    created_at = Column(DateTime, default=func.now())  # Tự động lưu thời gian tra cứu