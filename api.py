from fastapi import FastAPI, File, UploadFile, Form, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from sqlalchemy import func
import models
from database import engine, get_db
import torch
from torchvision import transforms
from PIL import Image
import io
import cv2
import numpy as np
from model_v2 import AgroVisionDeepCNN
import config
import os

models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="AgroVision AI API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Sınıfların Türkçeleştirilmiş Versiyonu
CLASSES = [
    'Biber - Bakteriyel Leke', 
    'Biber - Sağlıklı', 
    'Patates - Erken Yanıklık', 
    'Patates - Geç Yanıklık', 
    'Patates - Sağlıklı', 
    'Domates - Bakteriyel Leke', 
    'Domates - Erken Yanıklık', 
    'Domates - Geç Yanıklık', 
    'Domates - Yaprak Küfü', 
    'Domates - Septoria Yaprak Lekesi', 
    'Domates - Örümcek Akarları', 
    'Domates - Hedef Lekesi', 
    'Domates - Sarı Yaprak Kıvırcıklık Virüsü', 
    'Domates - Mozaik Virüsü', 
    'Domates - Sağlıklı'
]

device = torch.device('mps' if torch.backends.mps.is_available() else 'cpu')
model = AgroVisionDeepCNN(num_classes=len(CLASSES))
model_path = os.path.join(config.MODELS_DIR, "agrovision_cnn_v2.pth")



if os.path.exists(model_path):
    model.load_state_dict(torch.load(model_path, map_location=device))
    model.to(device)
    model.eval()
    print("AI Modeli Başarıyla Yüklendi!")
else:
    print("UYARI: Model dosyası (`agrovision_cnn_final.pth`) bulunamadı. Lütfen önce modali eğitin.")

val_transforms = transforms.Compose([
    transforms.Resize(config.IMAGE_SIZE),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])

@app.get("/")
def read_root():
    return {"message": "AgroVision AI API başarıyla çalışıyor"}

@app.post("/predict")
async def predict(
    file: UploadFile = File(...), 
    latitude: float = Form(None), 
    longitude: float = Form(None),
    db: Session = Depends(get_db)
):
    try:
        contents = await file.read()
        image = Image.open(io.BytesIO(contents)).convert('RGB')


        # --- Yapay Zeka Analizi ---
        input_tensor = val_transforms(image).unsqueeze(0).to(device)
        
        with torch.no_grad():
            outputs = model(input_tensor)
            probabilities = torch.nn.functional.softmax(outputs[0], dim=0)
            
        top3_prob, top3_catid = torch.topk(probabilities, 3)
        
        highest_confidence = top3_prob[0].item()
        if highest_confidence < 0.45:
            return {
                "success": False,
                "error": f"Model bu görselden emin olamadı (Güven: %{highest_confidence*100:.1f}). Lütfen yaprağı daha net çekin."
            }
        
        results = []
        for i in range(top3_prob.size(0)):
            results.append({
                "class_name": CLASSES[top3_catid[i].item()],
                "confidence": float(round(top3_prob[i].item() * 100, 2))
            })
            
        # Save highest confidence prediction to DB
        db_scan = models.ScanResult(
            class_name=results[0]["class_name"],
            confidence=results[0]["confidence"],
            latitude=latitude,
            longitude=longitude
        )
        db.add(db_scan)
        db.commit()
        db.refresh(db_scan)
            
        return {"success": True, "predictions": results}
        
    except Exception as e:
        return {"success": False, "error": str(e)}

@app.get("/stats")
def get_stats(db: Session = Depends(get_db)):
    total_scans = db.query(models.ScanResult).count()
    disease_counts = db.query(
        models.ScanResult.class_name, 
        func.count(models.ScanResult.id)
    ).group_by(models.ScanResult.class_name).all()
    
    return {
        "total_scans": total_scans,
        "diseases": [{"name": d[0], "count": d[1]} for d in disease_counts]
    }

@app.get("/map-data")
def get_map_data(db: Session = Depends(get_db)):
    scans = db.query(models.ScanResult).filter(
        models.ScanResult.latitude.isnot(None),
        models.ScanResult.longitude.isnot(None)
    ).all()
    
    return [{
        "id": s.id,
        "class_name": s.class_name,
        "latitude": s.latitude,
        "longitude": s.longitude,
        "timestamp": s.timestamp
    } for s in scans]

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
