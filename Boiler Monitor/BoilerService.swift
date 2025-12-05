import Foundation

@MainActor
class BoilerService: ObservableObject {
    // Your server base URL
    private let baseURL = URL(string: "https://heat.muddyroad.farm")!
    
    // 🔐 Same API key as in app.py (API_KEY)
    private let apiKey = "super-secret-mobile-key-123"
    
    @Published var status: BoilerStatus?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func fetchStatus() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Use the new mobile endpoint
            let statusURL = baseURL.appendingPathComponent("api/mobile_data")
            print("Requesting:", statusURL.absoluteString)
            
            var request = URLRequest(url: statusURL)
            request.httpMethod = "GET"
            
            // 👉 Add API key header
            request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Debug info
            if let httpResponse = response as? HTTPURLResponse {
                print("HTTP status:", httpResponse.statusCode)
            }
            print("Raw response:")
            print(String(data: data, encoding: .utf8) ?? "Unable to decode body as UTF-8")
            
            guard let httpResponse = response as? HTTPURLResponse,
                  200..<300 ~= httpResponse.statusCode else {
                throw URLError(.badServerResponse)
            }
            
            let decoded = try JSONDecoder().decode(BoilerStatus.self, from: data)
            self.status = decoded
        } catch {
            print("DETAILED ERROR:", error)
            self.errorMessage = "Failed to load boiler status."
        }
        
        isLoading = false
    }
}

