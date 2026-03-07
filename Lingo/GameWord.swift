//
//  GameWord.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 15.02.2026.
//

import Foundation

struct GameWord:Codable{ //json to swift or swift to json
    let id:String
    let text: String
    let length: Int
    let definition: String
    let isDaily: Bool
    
}
