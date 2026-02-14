//
//  GameTypes.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 16.01.2026.
//

import Foundation
 enum LetterState{ //enum durum struct icindekiler
    case correct
    case present
    case absent
    
}

struct LetterResult{
   let char: Character
    var state: LetterState
}

enum GameMode {
    case normal(wordLength: Int) 
    case timed(limit: Int, wordLength: Int)
    case daily
}
