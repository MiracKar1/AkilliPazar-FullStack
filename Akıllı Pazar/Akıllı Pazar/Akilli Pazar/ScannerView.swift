import SwiftUI
import VisionKit
import Vision

struct ScannerView: UIViewControllerRepresentable {
    // Tarama bitince metni ana ekrana yollayacak fonksiyon
    var completion: (String) -> Void
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scannerViewController = VNDocumentCameraViewController()
        scannerViewController.delegate = context.coordinator
        return scannerViewController
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(completion: completion)
    }
    
    // --- Coordinator (Olay Yöneticisi) ---
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        var completion: (String) -> Void
        
        init(completion: @escaping (String) -> Void) {
            self.completion = completion
        }
        
        // Fiş tarandığında burası çalışır
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            
            // İlk sayfayı al
            if scan.pageCount > 0 {
                let image = scan.imageOfPage(at: 0)
                // Görüntüyü yazıya çevir
                recognizeText(from: image)
            }
            
            controller.dismiss(animated: true)
        }
        
        // --- OCR (Yazı Okuma) Kısmı ---
        private func recognizeText(from image: UIImage) {
            guard let cgImage = image.cgImage else {
                completion("Hata: Görüntü işlenemedi.")
                return
            }
            
            let request = VNRecognizeTextRequest { [weak self] (request, error) in
                guard let observations = request.results as? [VNRecognizedTextObservation], error == nil else {
                    self?.completion("Metin okunamadı.")
                    return
                }
                
                // Parça parça okunan yazıları birleştir
                let fullText = observations.compactMap({ observation in
                    return observation.topCandidates(1).first?.string
                }).joined(separator: "\n")
                
                DispatchQueue.main.async {
                    if fullText.isEmpty {
                        self?.completion("Görüntüde metin bulunamadı.")
                    } else {
                        self?.completion(fullText)
                    }
                }
            }
            
            // Türkçe desteği ve hassas okuma ayarı
            request.recognitionLanguages = ["tr-TR", "en-US"]
            request.recognitionLevel = .accurate
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                completion("OCR Hatası: \(error.localizedDescription)")
            }
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            controller.dismiss(animated: true)
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            print("Tarama hatası: \(error.localizedDescription)")
            controller.dismiss(animated: true)
        }
    }
}
