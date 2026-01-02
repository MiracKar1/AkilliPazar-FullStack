from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel # <-- Bu satır çok önemli
from database import engine, get_db
import models

# Tabloları oluştur
models.Base.metadata.create_all(bind=engine)

app = FastAPI()

# --- İŞTE EKSİK OLAN KISIM BURASIYDI ---
# Telefondan gelen verinin kalıbını (Modelini) tanımlıyoruz.
class ReceiptInput(BaseModel):
    raw_text: str

@app.get("/")
def read_root():
    return {"durum": "Akıllı Pazar Backend Yayında! 🚀"}

@app.post("/upload-receipt/")
def upload_receipt(receipt: ReceiptInput, db: Session = Depends(get_db)):
    
    # --- BURASI TERMİNALE YAZDIRACAK ---
    print("\n" + "="*30)
    print("📢 TELEFONDAN GELEN FİŞ VERİSİ:")
    print(receipt.raw_text)
    print("="*30 + "\n")
    # -----------------------------------

    # Veritabanına kaydet
    db_receipt = models.ReceiptRaw(raw_text=receipt.raw_text)
    db.add(db_receipt)
    db.commit()
    db.refresh(db_receipt)
    
    return {
        "mesaj": "Fiş başarıyla sunucuya ulaştı! ✅",
        "id": db_receipt.id,
        "okunan_metin_ozeti": receipt.raw_text[:50] + "..."
    }