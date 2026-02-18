//
//  NetworkManager.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 16.02.2026.
//
import Foundation

class NetworkManager {
    static let shared = NetworkManager()
    
    private let urlString = "https://699216078f29113acd3d2359.mockapi.io/words"
    func fetchWords(completion: @escaping ([GameWord]?) -> Void) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Hata: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else {
                completion(nil)
                return
            }
            
            do {
                let decodedWords = try JSONDecoder().decode([GameWord].self, from: data)
                completion(decodedWords)
            } catch {
                print("JSON Çözme Hatası: \(error)")
                completion(nil)
            }
        }.resume() 
    }
}
