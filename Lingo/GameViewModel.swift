//
//  GameViewModel.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 13.02.2026.
//

import Foundation
final class GameViewModel{
    private let engine:GameEngine
   let gameMode: GameMode //normal,sürekli,günlük
    var onDataUpdate: (() -> Void)?
        var onGameFinished: ((Bool, String) -> Void)?
    init(secretWord: String, mode: GameMode) {
        self.gameMode = mode
        self.engine = GameEngine(secretWord: secretWord, wordLength: secretWord.count)
    }
    func handleLetterInput(_ letter: Character) {
        print("Basılan harf: \(letter)")
    }
    func submitCurrentGuess(guess: String) {
            if let results = engine.submit(guess: guess) {
                onDataUpdate?()
                
                // Oyun bitti mi kontrolü
                if engine.isSolved {
                    onGameFinished?(true, engine.secretWord)
                } else if engine.attemptsLeft == 0 {
                    onGameFinished?(false, engine.secretWord)
                }
            }
        }
}
