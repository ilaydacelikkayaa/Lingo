//
//  ViewController.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 16.01.2026.
//

import UIKit

enum GameState {
    case playing
    case won
    case lost
}

class ViewController: UIViewController,UITextFieldDelegate {
    var gameMode: GameMode = .normal(wordLength: 5)
    
    var viewModel: GameViewModel!
    private var engine : GameEngine?
    private  var gridView : GridView!
    private var currentWordObject: GameWord?
    private var currentRow = 0
    private var currentCol = 0
    private var currentGuess = ""
    private var currentState: GameState = .playing
    private let topBar = GameTopBarView()
    private let keyboardView = GameKeyboardView()
    
    
    private func startNewRow() {
        guard let engine = engine, gridView != nil else { return }
        let firstChar = Array(engine.secretWord)[0]
        currentGuess = String(firstChar)
        currentCol = 1
        gridView.setCell(row: currentRow, col: 0, letter: firstChar)
    }
    
    private func setupBackground() {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: 20/255, green: 30/255, blue: 60/255, alpha: 1).cgColor,
            UIColor(red: 10/255, green: 15/255, blue: 35/255, alpha: 1).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = view.bounds
        
        view.layer.insertSublayer(gradient, at: 0)
    }
    
    private func showGameResult(){
        guard let engine = engine ,
        let wordObject=currentWordObject
        else { return }

        let resultVC=GameResultViewController(
            isWin: currentState == .won,
            answer: engine.secretWord,
            definition: wordObject.definition
            
        )
        resultVC.modalPresentationStyle = .overFullScreen
        present(resultVC, animated: true)
        resultVC.onRestart = { [weak self] in
            self?.restartGame()
        }
        
    }
    // MARK: - Kelime Yükleme Mantığı (Tek Bir Noktadan)
    private func loadNewWord() {
        let length: Int
        switch self.gameMode {
        case .normal(let len), .timed(_, let len): length = len
        case .daily: length = 5
        }

        NetworkManager.shared.fetchWords(withLength: length) { [weak self] words in
            guard let self = self, let allWords = words else { return }
            
            DispatchQueue.main.async {
                var isDailyMode = false
                if case .daily = self.gameMode {
                    isDailyMode = true
                }

                let filtered = isDailyMode ? allWords.filter { $0.isDaily } : allWords
                
                guard let randomWord = filtered.randomElement() else { return }
                
                self.currentWordObject = randomWord
                self.setupGameWithWord(randomWord.text)
            }
        }
    }

    // MARK: - Restart Fonksiyonu (Daha Temiz)
    private func restartGame() {
        currentRow = 0
        currentCol = 0
        currentGuess = ""
        currentState = .playing
        
        keyboardView.resetKeyboard()
       
        gridView.clear()
        
        loadNewWord()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupCommonUI()
        loadNewWord()
    }
    private func setupCommonUI() {
        view.addSubview(topBar)
        topBar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            topBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            topBar.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            topBar.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    private func setupUI() {
        guard let engine = engine else { return }
        
        gridView = GridView(rows: engine.MaxAttempts, cols: engine.wordLength)
        gridView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(gridView)
        view.addSubview(keyboardView)
        keyboardView.translatesAutoresizingMaskIntoConstraints = false
        keyboardView.delegate = self
        
        NSLayoutConstraint.activate([
            gridView.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 24),
            gridView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gridView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            gridView.heightAnchor.constraint(equalToConstant: 400),
            
            
            keyboardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),            keyboardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            keyboardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            keyboardView.heightAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    private func setupGameWithWord(_ word: String) {
        self.engine = GameEngine(secretWord: word.lowercased(), wordLength: word.count)
        
        self.setupUI()
        self.startNewRow()
        
        print("Oyun Başladı! Hedef Kelime: \(word)")
    }
 
    
    private func clearGridUI() {
        gridView?.clear()
    }
    
    
  
}

extension ViewController: GameKeyboardDelegate {
    
    func keyboardDidTapLetter(_ letter: Character) {
        // Engine var mı ve oyun devam ediyor mu kontrolü
        guard let engine = engine, currentState == .playing else { return }
        
        if currentGuess.count < engine.wordLength {
            currentGuess.append(letter)
            currentCol = currentGuess.count - 1
            gridView.setCell(row: currentRow, col: currentCol, letter: letter)
        }
    }
    
    func keyboardDidTapDelete() {
        if currentGuess.count > 1 {
            currentGuess.removeLast()
            currentCol = currentGuess.count
            gridView.setCell(row: currentRow, col: currentCol, letter: Character?.none)
        }
    }
    
    func keyboardDidTapEnter() {
        guard let engine = engine else { return }
        
        if currentGuess.count == engine.wordLength {
            if let results = engine.submit(guess: currentGuess) {
                gridView.setResultRow(currentRow, results: results)
                
                // Klavye renklerini güncelleme
                results.forEach { keyboardView.updateKeyColor(letter: $0.char, state: $0.state) }
                
                if currentGuess.lowercased() == engine.secretWord.lowercased() {
                    currentState = .won
                    showGameResult()
                } else if currentRow == engine.MaxAttempts - 1 {
                    currentState = .lost
                    showGameResult()
                } else {
                    currentRow += 1
                    startNewRow()
                }
            }
        }
    }
}
