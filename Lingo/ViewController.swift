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
    var viewModel: GameViewModel!
    private let engine = GameEngine(secretWord: "kanun", wordLength: 5)
    private lazy var gridView = GridView(rows: engine.MaxAttempts, cols: engine.wordLength)
    private var currentRow = 0
    private var currentCol = 0
    private var currentGuess = ""
    private var currentState: GameState = .playing
    private let topBar = GameTopBarView()
    private let keyboardView = GameKeyboardView()

    
    private func startNewRow() {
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
        let resultVC=GameResultViewController(
            isWin: currentState == .won,
            answer: engine.secretWord

        )
        resultVC.modalPresentationStyle = .overFullScreen
         present(resultVC, animated: true)
        resultVC.onRestart = { [weak self] in //closure icinde self kullanıyorsan genelde weak self yaz
            self?.restartGame()
        }

    }
    private func setupUI() {
        view.addSubview(gridView)
        view.addSubview(keyboardView)
        keyboardView.translatesAutoresizingMaskIntoConstraints = false
                keyboardView.delegate = self
        
        NSLayoutConstraint.activate([
            keyboardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            keyboardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            
            keyboardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            
            keyboardView.heightAnchor.constraint(equalToConstant: 200)
        ])
    }
    private func restartGame() {
        currentRow = 0
        currentCol = 0
        currentGuess = ""
        currentState = .playing

      

        clearGridUI()
        startNewRow()
        keyboardView.resetKeyboard()
    }
    private func clearGridUI() {
        gridView.clear()
    }


    override func viewDidLoad() {
        
        topBar.translatesAutoresizingMaskIntoConstraints = false
        super.viewDidLoad()
        setupBackground()
         setupUI()
        view.backgroundColor = .systemBackground
        view.addSubview(topBar)
        view.addSubview(gridView)
        gridView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gridView)
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor,constant: 16), //üst bar
            topBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),//sag sol
            topBar.widthAnchor.constraint(equalTo: view.widthAnchor,multiplier:0.9), //genislik
             topBar.heightAnchor.constraint(equalToConstant: 56), //Yukseklik
                    
                    gridView.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 24),
                    gridView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                    gridView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9), // Ekranın %90'ı
            gridView.bottomAnchor.constraint(equalTo: keyboardView.topAnchor, constant: -20),                    gridView.heightAnchor.constraint(equalToConstant: 400),
                

        ])
       startNewRow()

    }
  


}

extension ViewController: GameKeyboardDelegate {
    
    func keyboardDidTapLetter(_ letter: Character) {
        if currentState != .playing { return } //oyun bittiyse klavye calısmayacak
        if currentGuess.count<engine.wordLength{
            currentGuess.append(letter)
            currentCol=currentGuess.count-1
            gridView.setCell(row: currentRow, col: currentCol, letter: letter)
        }
    }
    
    func keyboardDidTapDelete() {
        if currentGuess.count>1{
            currentGuess.removeLast()
            currentCol=currentGuess.count
            gridView.setCell(row: currentRow, col: currentCol, letter: nil)
        }
    }
    
    func keyboardDidTapEnter() {
        if currentGuess.count == engine.wordLength {
            if let results = engine.submit(guess: currentGuess) {
                gridView.setResultRow(currentRow, results: results)
                
                for result in results {
                    keyboardView.updateKeyColor(letter: result.char, state: result.state)
                }
                for result in results {
                    print("Boyanacak harf: \(result.char), Durum: \(result.state)") // Debug için ekle
                    keyboardView.updateKeyColor(letter: result.char, state: result.state)
                }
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
