from database import engine

try:
    with engine.connect() as conn:
        print("Kết nối SQL Server thành công!")
except Exception as e:
    print("Lỗi:", e)