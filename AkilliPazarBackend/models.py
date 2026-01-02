from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from database import Base
import datetime

# 1. MARKETLER TABLOSU
class Store(Base):
    __tablename__ = "stores"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True) # Örn: A101
    branch_name = Column(String)      # Örn: Kadıköy Şubesi
    latitude = Column(Float)          # Enlem
    longitude = Column(Float)         # Boylam

    # İlişki: Bir marketin bir sürü fiyat kaydı olabilir
    prices = relationship("Price", back_populates="store")

# 2. ÜRÜNLER TABLOSU
class Product(Base):
    __tablename__ = "products"

    id = Column(Integer, primary_key=True, index=True)
    barcode = Column(String, unique=True, index=True) # Barkod benzersizdir
    name = Column(String, index=True)                 # Örn: Sütaş Süt 1L
    image_url = Column(String, nullable=True)         # Resim linki

    # İlişki: Bir ürünün farklı marketlerde fiyatları olabilir
    prices = relationship("Price", back_populates="product")

# 3. FİYATLAR TABLOSU (Geçmiş Fiyatlar Dahil)
class Price(Base):
    __tablename__ = "prices"

    id = Column(Integer, primary_key=True, index=True)
    price = Column(Float)  # Fiyat (Örn: 24.50)
    created_at = Column(DateTime, default=datetime.datetime.utcnow) # Ne zaman eklendi?
    
    # Foreign Keys (Yabancı Anahtarlar - Bağlantılar)
    product_id = Column(Integer, ForeignKey("products.id"))
    store_id = Column(Integer, ForeignKey("stores.id"))

    # İlişkiler (Python tarafında erişim kolaylığı için)
    product = relationship("Product", back_populates="prices")
    store = relationship("Store", back_populates="prices")

# 4. HAM FİŞ VERİSİ (OCR Sonuçları)
class ReceiptRaw(Base):
    __tablename__ = "receipt_logs"
    
    id = Column(Integer, primary_key=True, index=True)
    raw_text = Column(String)  # OCR'dan gelen ham metin
    created_at = Column(DateTime, default=datetime.datetime.utcnow)