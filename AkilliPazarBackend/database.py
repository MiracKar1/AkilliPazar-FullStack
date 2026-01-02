from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.ext.declarative import declarative_base

# Mac M1'de varsayılan kullanıcı adınla şifresiz bağlanır.
# Eğer bağlantı hatası alırsan burayı güncellememiz gerekir.
SQLALCHEMY_DATABASE_URL = "postgresql://localhost/akillipazar"

# Motoru (Engine) çalıştırıyoruz
engine = create_engine(SQLALCHEMY_DATABASE_URL)

# Veritabanı oturumu (Session) oluşturucu
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Bu 'Base' sınıfı, tüm modellerimizin (tablolarımızın) atası olacak.
Base = declarative_base()

# Veritabanı bağlantısını güvenli açıp kapatmak için yardımcı fonksiyon
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()