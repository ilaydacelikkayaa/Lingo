//
//  GameViewModel.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 13.02.2026.
//

import Foundation
final class GameViewModel{
    
    private let engine: GameEngine
    let gameMode: GameMode
    
    private(set) var currentGuess: String = ""
    private let fixedFirstLetter: Character
    
    var onDataUpdate: (() -> Void)?
    var onGameFinished: ((Bool, String) -> Void)?
    var onError: ((String) -> Void)?
    
    init(secretWord: String, mode: GameMode) {
        self.gameMode = mode
        self.engine = GameEngine(secretWord: secretWord, wordLength: secretWord.count)
        self.fixedFirstLetter = secretWord.first!
        resetGuessWithFixedLetter()
    }
    
    private func resetGuessWithFixedLetter() {
            currentGuess = String(fixedFirstLetter)
            onDataUpdate?()
        }
    
    func handleLetterInput(_ letter: Character) {
        if currentGuess.count < engine.wordLength {
            currentGuess.append(letter)
            onDataUpdate?()
        }
    }
    
    func handleBackspace() {
            if currentGuess.count > 1 {
                currentGuess.removeLast()
                onDataUpdate?()
            } else {
                print("Hata: İlk harf sistem tarafından verildiği için silinemez!")
            }
        }
    
    func submitGuess() {
            guard currentGuess.count == engine.wordLength else { return }

            if let _ = engine.submit(guess: currentGuess) {
                if !engine.isSolved && engine.attemptsLeft > 0 {
                    resetGuessWithFixedLetter()
                }
                
                checkGameStatus()
            }
        }
    
    private func checkGameStatus() {
                if engine.isSolved {
                    onGameFinished?(true, engine.secretWord)
                } else if engine.attemptsLeft == 0 {
                    onGameFinished?(false, engine.secretWord)
                }
            }
        }
        

