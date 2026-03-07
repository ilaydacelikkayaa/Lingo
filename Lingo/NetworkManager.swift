import Foundation

final class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    private let baseURL = "https://699216078f29113acd3d2359.mockapi.io/words"

    func fetchWords(withLength length: Int, completion: @escaping ([GameWord]?) -> Void) {
        
        let urlWithFilter = "\(baseURL)?length=\(length)"
        
        guard let url = URL(string: urlWithFilter) else {
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Network Error: \(error.localizedDescription)")
                DispatchQueue.main.async { completion(nil) }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let decodedWords = try decoder.decode([GameWord].self, from: data)
                
                DispatchQueue.main.async {
                    completion(decodedWords)
                }
            } catch {
                print("Decoding Error: \(error)")
                DispatchQueue.main.async { completion(nil) }
            }
        }.resume()
    }
}
