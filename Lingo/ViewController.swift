//
//  ViewController.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 16.01.2026.
//

import UIKit

var currentState: GameState = .start

class ViewController: UIViewController,UITextFieldDelegate {
    //MARK: -Properties
    var gameMode: GameMode = .normal(wordLength: 5)
    private var engine : GameEngine?
    private var currentWordObject: GameWord?
    private var currentState: GameState = .playing

    // MARK: - Game Metrics (Sayaçlar ve İndeksler)
    private var gameTimer: Timer?
    private var timeLeft: Int = 0
    private var currentRow = 0
    private var currentCol = 0
    private var currentGuess = ""
    
    // MARK: - UI Components (Görsel Bileşenler)
    private var gridView: GridView!
    private let topBar = GameTopBarView()
    private let keyboardView = GameKeyboardView()
    
    // MARK: - Daily Mode UI Elements
    private let dailyInfoView = UIView()
    private let dailyBadgeLabel = UILabel()
    private let trophyImageView = UIImageView()
    

    
    // MARK: - Business Logic (Oyun Mantığı)
    private func loadNewWord() {
        let length: Int
        switch self.gameMode {
        case .normal(let len), .timed(_, let len):
            length = len
        case .daily:
            length = 5
        }

        NetworkManager.shared.fetchWords(withLength: length) { [weak self] words in
            guard let self = self, let allWords = words else { return }
            
            DispatchQueue.main.async {
                var isDailyMode = false
                var timeLimit: Int?

                switch self.gameMode {
                case .daily:
                    isDailyMode = true
                case .timed(let limit, _):
                    timeLimit = limit
                default:
                    break
                }

                let filtered = isDailyMode ? allWords.filter { $0.isDaily } : allWords
                guard let randomWord = filtered.randomElement() else { return }
                
                self.currentWordObject = randomWord
                self.setupGameWithWord(randomWord.text)

                if let limit = timeLimit {
                    self.startTimer(duration: limit)
                } else {
                    self.stopTimer()
                    self.topBar.setTitle("BINGO")
                }
            }
        }
    }
    private func setupGameWithWord(_ word: String) {
        self.engine = GameEngine(secretWord: word.lowercased(), wordLength: word.count)
        
        self.setupUI()
        self.startNewRow()
        
        print("Game is starting target word: \(word)")
    }
    private func startNewRow() {
        guard let engine = engine, gridView != nil else { return }
        let firstChar = Array(engine.secretWord)[0]
        currentGuess = String(firstChar)
        currentCol = 1
        gridView.setCell(row: currentRow, col: 0, letter: firstChar)
    }
    
    // MARK: - Timer Management
    private func startTimer(duration: Int) {
        stopTimer()
        
        timeLeft = duration
        updateTimerLabel()
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeLeft > 0 {
                self.timeLeft -= 1
                self.updateTimerLabel()
            } else {
                self.stopTimer()
                self.timeIsUp()
            }
        }
    }
    
    private func stopTimer() {
        gameTimer?.invalidate()
        gameTimer = nil
    }
    private func updateTimerLabel() {
        let minutes = timeLeft / 60
        let seconds = timeLeft % 60
        let timeString = String(format: "%02d:%02d", minutes, seconds)
        
        topBar.setTitle("TIME: \(timeString)")
        
        if timeLeft <= 30 && timeLeft > 0 {
            topBar.setTitleColor(.systemRed)
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            UIView.animate(withDuration: 0.2, animations: {
                self.topBar.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            }) { _ in
                UIView.animate(withDuration: 0.2) {
                    self.topBar.transform = .identity
                }
            }
        }
    }
    private func timeIsUp() {
        currentState = .lost
        showGameResult()
    }
    
    // MARK: - UI Layout & Setup
    
    private func setupCommonUI() {
        view.addSubview(topBar)
        topBar.delegate = self
        topBar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            topBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            topBar.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            topBar.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    private func setupBackground() {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: 240/255, green: 242/255, blue: 255/255, alpha: 1).cgColor,
            UIColor.white.cgColor 
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradient.frame = view.bounds
        
        view.layer.sublayers?.filter { $0 is CAGradientLayer }.forEach { $0.removeFromSuperlayer() }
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
        if case .daily = self.gameMode {
            setupDailySpecialUI()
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
    

 
    
    private func clearGridUI() {
        gridView?.clear()
    }
    private func setupDailySpecialUI() {
        dailyBadgeLabel.text = "DAILY CHALLENGE"
        dailyBadgeLabel.font = .systemFont(ofSize: 12, weight: .black)
        dailyBadgeLabel.textColor = .white
        dailyBadgeLabel.backgroundColor = .systemOrange
        dailyBadgeLabel.layer.cornerRadius = 6
        dailyBadgeLabel.clipsToBounds = true
        dailyBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        trophyImageView.image = UIImage(systemName: "trophy.fill")
        trophyImageView.tintColor = .systemYellow
        trophyImageView.contentMode = .scaleAspectFit
        trophyImageView.translatesAutoresizingMaskIntoConstraints = false
        
        dailyInfoView.backgroundColor = UIColor(red: 255/255, green: 242/255, blue: 200/255, alpha: 1)
        dailyInfoView.layer.cornerRadius = 12
        dailyInfoView.layer.borderWidth = 1
        dailyInfoView.layer.borderColor = UIColor.systemOrange.withAlphaComponent(0.3).cgColor
        dailyInfoView.translatesAutoresizingMaskIntoConstraints = false
        
        let infoLabel = UILabel()
        infoLabel.text = "You have only one chance for this word today. This is where champions are made!"
        infoLabel.font = .systemFont(ofSize: 13, weight: .medium)
        infoLabel.textColor = .brown
        infoLabel.numberOfLines = 0
        infoLabel.textAlignment = .center
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        
        dailyInfoView.addSubview(infoLabel)
        view.addSubview(dailyInfoView)
        view.addSubview(dailyBadgeLabel)
        view.addSubview(trophyImageView)
        
        NSLayoutConstraint.activate([
            dailyBadgeLabel.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 8),
            dailyBadgeLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dailyBadgeLabel.heightAnchor.constraint(equalToConstant: 24),
            
            trophyImageView.centerYAnchor.constraint(equalTo: dailyBadgeLabel.centerYAnchor),
            trophyImageView.leadingAnchor.constraint(equalTo: dailyBadgeLabel.trailingAnchor, constant: 8),
            trophyImageView.widthAnchor.constraint(equalToConstant: 20),
            
            dailyInfoView.topAnchor.constraint(equalTo: dailyBadgeLabel.bottomAnchor, constant: 12),
            dailyInfoView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dailyInfoView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            
            infoLabel.topAnchor.constraint(equalTo: dailyInfoView.topAnchor, constant: 10),
            infoLabel.bottomAnchor.constraint(equalTo: dailyInfoView.bottomAnchor, constant: -10),
            infoLabel.leadingAnchor.constraint(equalTo: dailyInfoView.leadingAnchor, constant: 15),
            infoLabel.trailingAnchor.constraint(equalTo: dailyInfoView.trailingAnchor, constant: -15)
        ])
    }
    

  
}
// MARK: - Keyboard Delegate Extension
extension ViewController: GameKeyboardDelegate {
    
    func keyboardDidTapLetter(_ letter: Character) {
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
// MARK: - TopBar Actions
extension ViewController: GameTopBarDelegate {
    func didTapBack() {
        stopTimer()
        dismiss(animated: true, completion: nil)
    }
    
    func didTapReset() {
        restartGame()
    }
}
