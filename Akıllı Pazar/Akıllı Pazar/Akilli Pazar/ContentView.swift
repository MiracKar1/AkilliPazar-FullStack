import SwiftUI

struct ContentView: View {
    @State private var isScannerPresented = false
    @State private var scannedMessages: [String] = []
    
    // --- DİKKAT: BURAYA KENDİ BİLGİSAYARININ IP ADRESİNİ YAZ ---
    // Terminale 'ipconfig getifaddr en0' yazarak bulduğun IP.
    // Örnek: "http://192.168.1.35:8000/upload-receipt/"
    let serverURL = "https://f002015cf502.ngrok-free.app/upload-receipt/"
    
    var body: some View {
        NavigationView {
            VStack {
                // Mesaj Listesi
                List {
                    ForEach(scannedMessages, id: \.self) { message in
                        Text(message)
                            .font(.system(size: 14))
                    }
                }
                
                Spacer()
                
                // Tara Butonu
                Button(action: {
                    isScannerPresented = true
                }) {
                    HStack {
                        Image(systemName: "doc.viewfinder")
                        Text("Fiş Tara ve Gönder")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                .padding()
            }
            .navigationTitle("Akıllı Pazar")
            .sheet(isPresented: $isScannerPresented) {
                ScannerView { fullText in
                    // 1. Kullanıcıya bilgi ver
                    self.scannedMessages.insert("⏳ Sunucuya gönderiliyor...", at: 0)
                    
                    // 2. Fonksiyonu çağır
                    sendToServer(text: fullText)
                }
            }
        }
    }
    
    // --- TEMİZLENMİŞ FONKSİYON ---
        func sendToServer(text: String) {
            // URL kontrolü
            guard let url = URL(string: serverURL) else { return }
            
            // JSON verisini hazırla
            let body: [String: Any] = ["raw_text": text]
            let jsonData = try? JSONSerialization.data(withJSONObject: body)
            
            // İstek ayarları
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.httpBody = jsonData
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            // --- Ngrok Engelini Aşmak İçin Gerekli Ayarlar ---
            request.setValue("true", forHTTPHeaderField: "ngrok-skip-browser-warning")
            request.setValue("AkilliPazarApp", forHTTPHeaderField: "User-Agent")
            
            // Gönderme işlemi
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    if let error = error {
                        self.scannedMessages.insert("Hata: \(error.localizedDescription)", at: 0)
                        return
                    }
                    
                    if let data = data, let responseString = String(data: data, encoding: .utf8) {
                        self.scannedMessages.insert("Sunucu Cevabı: \(responseString)", at: 0)
                    }
                }
            }.resume()
        }
}

#Preview {
    ContentView()
}
