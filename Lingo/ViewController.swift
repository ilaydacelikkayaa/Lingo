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

class ViewController: UIViewController,UITextFieldDelegate { // UITextFieldDelegate protokolü, kullanıcı etkileşimlerini
    // yakalamak için kullanılan bir iletişim köprüsüdür.
    
    // Ana ekrandan (HomeViewController) gelecek olan oyun modu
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
        resultVC.onRestart = { [weak self] in //closure icinde self kullanıyorsan genelde weak self yaz
            self?.restartGame()
        }
        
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
    private func restartGame() {
        currentRow = 0
        currentCol = 0
        currentGuess = ""
        currentState = .playing
        clearGridUI()
        startNewRow()
        keyboardView.resetKeyboard()
        
        // Aynı moda göre tekrar kelime çek
        NetworkManager.shared.fetchWords { [weak self] words in
            guard let self = self,
                  let allWords = words else { return }
            
            let filteredWords: [GameWord]
            switch self.gameMode {
            case .normal(let length),
                 .timed(_, let length):
                filteredWords = allWords.filter { $0.length == length && $0.isDaily == false }
            case .daily:
                filteredWords = allWords.filter { $0.isDaily }
            }
            
            guard let randomWord = filteredWords.randomElement() else {
                print("Restart için uygun kelime bulunamadı")
                return
            }
            
            DispatchQueue.main.async {
                self.currentWordObject = randomWord
                self.engine = GameEngine(
                    secretWord: randomWord.text.lowercased(),
                    wordLength: randomWord.text.count
                )
                
                // Grid'i tamamen yeniden kur
                self.gridView.removeFromSuperview()
                self.gridView = GridView(
                    rows: self.engine!.MaxAttempts,
                    cols: self.engine!.wordLength
                )
                self.gridView.translatesAutoresizingMaskIntoConstraints = false
                self.view.addSubview(self.gridView)
                
                NSLayoutConstraint.activate([
                    self.gridView.topAnchor.constraint(equalTo: self.topBar.bottomAnchor, constant: 24),
                    self.gridView.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
                    self.gridView.widthAnchor.constraint(equalTo: self.view.widthAnchor, multiplier: 0.9),
                    self.gridView.heightAnchor.constraint(equalToConstant: 400)
                ])
                
                self.startNewRow()
            }
        }
    }
    
    private func clearGridUI() {
        gridView?.clear()
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupBackground()
        view.backgroundColor = .systemBackground
        
        view.addSubview(topBar)
        topBar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            topBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            topBar.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            topBar.heightAnchor.constraint(equalToConstant: 56)
            
        ])
        
        NetworkManager.shared.fetchWords { [weak self] words in
            guard let self = self,
                  let allWords = words else {
                print("Hata: Kelimeler MockAPI'den yüklenemedi!")
                return
            }
            
            // gameMode'a göre uygun kelime seçimi
            let filteredWords: [GameWord]
            switch self.gameMode {
            case .normal(let length),
                 .timed(_, let length):
                filteredWords = allWords.filter { $0.length == length && $0.isDaily == false }
            case .daily:
                filteredWords = allWords.filter { $0.isDaily }
            }
            
            guard let randomWord = filteredWords.randomElement() else {
                print("Uygun kelime bulunamadı")
                return
            }
            
            DispatchQueue.main.async {
                self.currentWordObject = randomWord
                print("Definition:", randomWord.definition)
                self.setupGameWithWord(randomWord.text)
            }
        }
        
        
        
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
