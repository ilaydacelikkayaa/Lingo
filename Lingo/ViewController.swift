import UIKit

final class ViewController: UIViewController {

    // MARK: - Properties
    var gameMode: GameMode = .normal(wordLength: 5)
    
    private let homeButton = UIButton(type: .system)
    private var engine: GameEngine?
    private var currentWordObject: GameWord?
    private var currentState: GameState = .playing
    
    private var gameTimer: Timer?
    private var timeLeft: Int = 0
    
    private var currentRow = 0
    private var currentCol = 0
    private var currentGuess = ""
    
    private var todayKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    // MARK: - UI Components
    private var gridView: GridView!
    private let topBar = GameTopBarView()
    private let keyboardView = GameKeyboardView()
    private let trophyImageView = UIImageView()
    
    // Lazy loading UI for Daily Lock
    private lazy var lockOverlayView: UIView = {
        let view = UIView()
        view.backgroundColor = .black.withAlphaComponent(0.55)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let lockImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "lock.fill"))
        iv.tintColor = .white
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let lockLabel: UILabel = {
        let label = UILabel()
        label.text = "Today's challenge already completed"
        label.textColor = .white
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBaseUI()
        loadNewWord()
    }

    // MARK: - Setup Logic
    private func setupBaseUI() {
        setupBackground()
        setupTopBar()
        
        if case .daily = gameMode {
            setupDailyTrophyUI()
        }
    }

    private func setupGameWithWord(_ word: String) {
        engine = GameEngine(secretWord: word.lowercased(), wordLength: word.count)
        
        setupMainGridAndKeyboard()
        startNewRow()

        if case .daily = gameMode, isDailyCompleted() {
            showDailyLockedScreen()
        }
    }
}

// MARK: - Network & Data
private extension ViewController {
    func loadNewWord() {
        let length: Int
        switch gameMode {
        case .normal(let len), .timed(_, let len): length = len
        case .daily: length = 5
        }
        
        NetworkManager.shared.fetchWords(withLength: length) { [weak self] words in
            guard let self = self, let allWords = words else { return }
            
            DispatchQueue.main.async {
                let wordList: [GameWord]
                if case .daily = self.gameMode {
                    let dailyWords = allWords.filter { $0.isDaily }
                    wordList = dailyWords.isEmpty ? allWords : dailyWords
                } else {
                    wordList = allWords.filter { !$0.isDaily }
                }
                
                guard let randomWord = wordList.randomElement() else { return }
                self.currentWordObject = randomWord
                self.setupGameWithWord(randomWord.text)
                self.configureTimerForMode()
            }
        }
    }

    func isDailyCompleted() -> Bool {
        UserDefaults.standard.bool(forKey: "daily_completed_\(todayKey)")
    }
}

// MARK: - Game Actions
private extension ViewController {
    func startNewRow() {
        guard let engine = engine, gridView != nil else { return }
        
        let firstChar = Array(engine.secretWord)[0]
        currentGuess = String(firstChar)
        currentCol = 1
        
        gridView.setCell(row: currentRow, col: 0, letter: firstChar)
    }
    
    func restartGame() {
        currentRow = 0
        currentCol = 0
        currentGuess = ""
        currentState = .playing
        
        keyboardView.resetKeyboard()
        gridView.clear()
        loadNewWord()
    }
    
    func showGameResult() {
        if case .daily = gameMode {
            UserDefaults.standard.set(true, forKey: "daily_completed_\(todayKey)")
        }
        
        guard let engine = engine, let wordObject = currentWordObject else { return }
        
        let resultVC = GameResultViewController(
            isWin: currentState == .won,
            answer: engine.secretWord,
            definition: wordObject.definition
        )
        resultVC.modalPresentationStyle = .overFullScreen
        
        if case .daily = gameMode {
            resultVC.onRestart = nil
        } else {
            resultVC.onRestart = { [weak self] in self?.restartGame() }
        }
        
        present(resultVC, animated: true)
    }
}

// MARK: - Timer Logic
private extension ViewController {
    func configureTimerForMode() {
        if case .timed(let limit, _) = gameMode {
            startTimer(duration: limit)
        } else {
            stopTimer()
            topBar.setTitle("BINGO")
            topBar.setTitleColor(.systemOrange)
        }
    }

    func startTimer(duration: Int) {
        stopTimer()
        timeLeft = duration
        updateTimerLabel()
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeLeft > 0 {
                self.timeLeft -= 1
                self.updateTimerLabel()
            } else {
                self.stopTimer()
                self.currentState = .lost
                self.showGameResult()
            }
        }
    }
    
    func stopTimer() {
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    func updateTimerLabel() {
        let minutes = timeLeft / 60
        let seconds = timeLeft % 60
        topBar.setTitle(String(format: "TIME: %02d:%02d", minutes, seconds))
    }
}

// MARK: - UI Layout & Constraints
private extension ViewController {
    func setupBackground() {
        let gradient = CAGradientLayer()
        gradient.colors = [UIColor(red: 240/255, green: 242/255, blue: 255/255, alpha: 1).cgColor, UIColor.white.cgColor]
        gradient.frame = view.bounds
        view.layer.insertSublayer(gradient, at: 0)
    }

    func setupTopBar() {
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

    func setupMainGridAndKeyboard() {
        guard let engine = engine else { return }
        gridView?.removeFromSuperview()
        
        gridView = GridView(rows: engine.MaxAttempts, cols: engine.wordLength)
        gridView.translatesAutoresizingMaskIntoConstraints = false
        keyboardView.translatesAutoresizingMaskIntoConstraints = false
        keyboardView.delegate = self
        
        view.addSubview(gridView)
        view.addSubview(keyboardView)
        
        NSLayoutConstraint.activate([
            gridView.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 24),
            gridView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gridView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            gridView.heightAnchor.constraint(equalToConstant: 400),
            
            keyboardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            keyboardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            keyboardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            keyboardView.heightAnchor.constraint(equalToConstant: 200)
        ])
    }

    func setupDailyTrophyUI() {
        trophyImageView.image = UIImage(systemName: "trophy.fill")
        trophyImageView.tintColor = .systemYellow
        trophyImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(trophyImageView)
        
        NSLayoutConstraint.activate([
            trophyImageView.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 8),
            trophyImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            trophyImageView.widthAnchor.constraint(equalToConstant: 28),
            trophyImageView.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    func showDailyLockedScreen() {
        view.addSubview(lockOverlayView)
        lockOverlayView.addSubview(lockImageView)
        lockOverlayView.addSubview(lockLabel)
        
        gridView.isUserInteractionEnabled = false
        keyboardView.isUserInteractionEnabled = false
        homeButton.setTitle("Back to Menu", for: .normal)
        homeButton.setTitleColor(.white, for: .normal)
        homeButton.backgroundColor = .systemOrange
        homeButton.layer.cornerRadius = 10
        homeButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        homeButton.translatesAutoresizingMaskIntoConstraints = false

        homeButton.addTarget(self, action: #selector(goHomeTapped), for: .touchUpInside)

        lockOverlayView.addSubview(homeButton)
        
        NSLayoutConstraint.activate([
            lockOverlayView.topAnchor.constraint(equalTo: view.topAnchor),
            lockOverlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            lockOverlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            lockOverlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            lockImageView.centerXAnchor.constraint(equalTo: lockOverlayView.centerXAnchor),
            lockImageView.centerYAnchor.constraint(equalTo: lockOverlayView.centerYAnchor, constant: -30),
            lockImageView.widthAnchor.constraint(equalToConstant: 50),
            lockImageView.heightAnchor.constraint(equalToConstant: 50),
            
            lockLabel.topAnchor.constraint(equalTo: lockImageView.bottomAnchor, constant: 20),
            lockLabel.centerXAnchor.constraint(equalTo: lockOverlayView.centerXAnchor),
            lockLabel.leadingAnchor.constraint(equalTo: lockOverlayView.leadingAnchor, constant: 40),
            lockLabel.trailingAnchor.constraint(equalTo: lockOverlayView.trailingAnchor, constant: -40),
            homeButton.topAnchor.constraint(equalTo: lockLabel.bottomAnchor, constant: 25),
            homeButton.centerXAnchor.constraint(equalTo: lockOverlayView.centerXAnchor),
            homeButton.widthAnchor.constraint(equalToConstant: 160),
            homeButton.heightAnchor.constraint(equalToConstant: 44)
        ])

    }
    @objc private func goHomeTapped() {
        dismiss(animated: true)
    }
}

// MARK: - GameKeyboardDelegate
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
            gridView.setCell(row: currentRow, col: currentCol, letter: nil)
        }
    }
    
    func keyboardDidTapEnter() {
        guard let engine = engine, currentGuess.count == engine.wordLength else { return }
        
        guard let results = engine.submit(guess: currentGuess) else { return }
        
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

// MARK: - GameTopBarDelegate
extension ViewController: GameTopBarDelegate {
    func didTapBack() {
        stopTimer()
        dismiss(animated: true)
    }
    
    func didTapReset() {
        if case .daily = gameMode { return }
        restartGame()
    }
}
