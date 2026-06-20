import os
import torch
import torch.nn as nn
import torch.optim as optim
from torch.optim.lr_scheduler import ReduceLROnPlateau
from model_v2 import AgroVisionDeepCNN
from dataset import get_dataloaders
import config

def train_model():
    train_loader, val_loader = get_dataloaders()
    
    if train_loader is None or val_loader is None:
        print("Error: Could not load data.")
        return

    num_classes = len(train_loader.dataset.classes)
    print(f"Found {num_classes} classes: {train_loader.dataset.classes}")

    # Donanım Hızlandırma Seçimi (MPS - Mac, CUDA - Nvidia)
    if torch.cuda.is_available():
        device = torch.device("cuda")
        print("Using NVIDIA CUDA GPUs...")
    elif torch.backends.mps.is_available():
        device = torch.device("mps")
        print("Using Apple Silicon (MPS) Hardware Acceleration! 🚀")
    else:
        device = torch.device("cpu")
        print("Using standard CPU. (This will be slow)")

    model = AgroVisionDeepCNN(num_classes=num_classes).to(device)
    
    # Weight decay ekledik, ezberlemeyi (overfitting) önler
    optimizer = optim.Adam(model.parameters(), lr=config.LEARNING_RATE, weight_decay=1e-4)
    
    # Öğrenme hızını duraksama olunca düşüren akıllı sistem
    scheduler = ReduceLROnPlateau(optimizer, mode='min', factor=0.3, patience=3)
    
    # ------------------ SINIF DENGELEME (CLASS BALANCING) ------------------
    class_counts = [0] * num_classes
    for _, label in train_loader.dataset.samples:
        class_counts[label] += 1
        
    print(f"Eğitimdeki Sınıf Dağılımı: {class_counts}")
    
    # Az olan fotoğrafa yüksek ceza puanı (Weight), çok olan fotoğrafa düşük ceza puanı ver:
    weights = [1.0 / count if count > 0 else 0.0 for count in class_counts]
    class_weights = torch.FloatTensor(weights).to(device)
    
    criterion = nn.CrossEntropyLoss(weight=class_weights)
    print("✅ Weighted Loss (Dengeleme) Başarıyla Aktif Edildi!")
    # ------------------------------------------------------------------------

    best_val_acc = 0.0
    epochs_to_run = config.NUM_EPOCHS

    print(f"Eğitim başlıyor (Bölüm 2: Derin CNN)... Toplam Tur (Epoch): {epochs_to_run}")

    for epoch in range(epochs_to_run):
        model.train()
        running_loss = 0.0
        correct = 0
        total = 0

        for batch_idx, (inputs, labels) in enumerate(train_loader):
            inputs, labels = inputs.to(device), labels.to(device)

            optimizer.zero_grad()
            outputs = model(inputs)
            loss = criterion(outputs, labels)
            
            loss.backward()
            optimizer.step()

            running_loss += loss.item() * inputs.size(0)
            _, predicted = torch.max(outputs.data, 1)
            total += labels.size(0)
            correct += (predicted == labels).sum().item()
            
            # Print batch progress every 50 batches
            if batch_idx % 50 == 0:
                print(f"  Batch {batch_idx}/{len(train_loader)} - Loss: {loss.item():.4f}")

        epoch_loss = running_loss / len(train_loader.dataset)
        epoch_acc = correct / total

        # Validation
        model.eval()
        val_loss = 0.0
        val_correct = 0
        val_total = 0
        
        with torch.no_grad():
            for inputs, labels in val_loader:
                inputs, labels = inputs.to(device), labels.to(device)
                outputs = model(inputs)
                loss = criterion(outputs, labels)
                
                val_loss += loss.item() * inputs.size(0)
                _, predicted = torch.max(outputs.data, 1)
                val_total += labels.size(0)
                val_correct += (predicted == labels).sum().item()
                
        val_epoch_loss = val_loss / len(val_loader.dataset)
        val_epoch_acc = val_correct / val_total

        # Scheduler update
        scheduler.step(val_epoch_loss)

        print(f"==================================================")
        print(f"Epoch [{epoch+1}/{epochs_to_run}] Tamamlandı:")
        print(f"Train Loss: {epoch_loss:.4f} | Train Acc: %{epoch_acc*100:.2f}")
        print(f"Val Loss:   {val_epoch_loss:.4f} | Val Acc:   %{val_epoch_acc*100:.2f}")
              
        if val_epoch_acc > best_val_acc:
            best_val_acc = val_epoch_acc
            torch.save(model.state_dict(), os.path.join(config.MODELS_DIR, "agrovision_cnn_v2.pth"))
            print(f"⭐⭐⭐ Yeni en iyi model 'agrovision_cnn_v2.pth' kaydedildi! ⭐⭐⭐")
        print(f"==================================================\n")

    print(f"Tebrikler! V2 eğitimi tamamlandı. En iyi doğruluk oranı: %{best_val_acc*100:.2f}")

if __name__ == "__main__":
    train_model()
