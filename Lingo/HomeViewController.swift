import UIKit

final class HomeViewController: UIViewController {
    
    // MARK: - Properties
    private var selectedLength: Int = 5
    private var activeModeType: ModeType = .classic
    
    // Daily modun bugün oynanıp oynanmadığını kontrol için anahtar
    private let dailyPlayedDateKey = "dailyPlayedDate"
    
    private var selectedMode: GameMode {
        switch activeModeType {
        case .classic: return .normal(wordLength: selectedLength)
        case .timed:   return .timed(limit: 60, wordLength: selectedLength)
        case .daily:   return .daily
        }
    }

    private let backgroundImageView = UIImageView()
    private let dimOverlayView = UIView()
    private let logoImageView = UIImageView()
    private let playButton = UIButton(type: .system)
    
    private let classicButton = UIButton(type: .system)
    private let timedButton   = UIButton(type: .system)
    private let dailyButton   = UIButton(type: .system)
    
    private let button4 = UIButton(type: .system)
    private let button5 = UIButton(type: .system)
    private let button6 = UIButton(type: .system)

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    // MARK: - UI Setup
    private func setupUI() {
        setupBackground()
        setupLogo()
        setupPlayButton()
        setupModeStack()
        setupLetterStack()
        
        // Başlangıç durumu
        updateModeSelectionUI()
        updateLetterSelectionUI()
    }

    private func setupModeStack() {
        let stack = UIStackView(arrangedSubviews: [classicButton, timedButton, dailyButton])
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        
        configureModeButton(classicButton, title: "CLASSIC", type: .classic)
        configureModeButton(timedButton, title: "TIMED", type: .timed)
        configureModeButton(dailyButton, title: "DAILY", type: .daily)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.bottomAnchor.constraint(equalTo: playButton.topAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            stack.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func setupLetterStack() {
        let buttons = [button4, button5, button6]
        let lengths = [4, 5, 6]
        
        for (index, button) in buttons.enumerated() {
            configureLetterButton(button, length: lengths[index])
        }

        let stack = UIStackView(arrangedSubviews: buttons)
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 15
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.bottomAnchor.constraint(equalTo: classicButton.topAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            stack.heightAnchor.constraint(equalToConstant: 80)
        ])
    }

    // MARK: - Configuration Helpers
    private func configureModeButton(_ button: UIButton, title: String, type: ModeType) {
        button.setTitle(title, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        button.tag = type.rawValue
        button.addTarget(self, action: #selector(modeTapped(_:)), for: .touchUpInside)
    }

    private func configureLetterButton(_ button: UIButton, length: Int) {
        let title = "\(length)\nLetter\nWords"
        let attrTitle = NSMutableAttributedString(string: title)
        attrTitle.addAttribute(.font, value: UIFont.systemFont(ofSize: 28, weight: .black), range: NSRange(location: 0, length: 1))
        
        button.setAttributedTitle(attrTitle, for: .normal)
        button.titleLabel?.numberOfLines = 0
        button.titleLabel?.textAlignment = .center
        button.backgroundColor = .white
        button.layer.cornerRadius = 16
        button.tag = length
        button.addTarget(self, action: #selector(lengthTapped(_:)), for: .touchUpInside)
    }

    // MARK: - Actions
    @objc private func modeTapped(_ sender: UIButton) {
        let tappedType = ModeType(rawValue: sender.tag) ?? .classic
        
        // Daily moda geçmek isterse ve bugün zaten oynandıysa, kilit ekranı göster
        if tappedType == .daily && hasPlayedDailyToday() {
            showDailyLockedAlert()
            return
        }
        
        activeModeType = tappedType
        updateModeSelectionUI()
        
        let isDaily = activeModeType == .daily
        [button4, button5, button6].forEach {
            $0.isEnabled = !isDaily
            $0.alpha = isDaily ? 0.4 : 1.0
        }
    }

    @objc private func lengthTapped(_ sender: UIButton) {
        selectedLength = sender.tag
        updateLetterSelectionUI()
    }

    @objc private func playTapped() {
        // Daily seçiliyse ve bugün oynandıysa, oyunu açma
        if activeModeType == .daily && hasPlayedDailyToday() {
            showDailyLockedAlert()
            return
        }
        
        let gameVC = ViewController()
        gameVC.gameMode = selectedMode
        gameVC.modalPresentationStyle = .fullScreen
        present(gameVC, animated: true)
    }

    // MARK: - UI Updates (Animasyonlu)
    private func updateModeSelectionUI() {
        let buttons = [classicButton, timedButton, dailyButton]
        buttons.forEach { button in
            let isSelected = button.tag == activeModeType.rawValue
            button.backgroundColor = isSelected ? .systemYellow : .systemGray4
            button.setTitleColor(isSelected ? .black : .label, for: .normal)
        }
        
        // Eğer daily bugün oynandıysa butonu pasifleştir
        if hasPlayedDailyToday() {
            dailyButton.isEnabled = false
            dailyButton.alpha = 0.5
        } else {
            dailyButton.isEnabled = true
            dailyButton.alpha = 1.0
        }
    }

    private func updateLetterSelectionUI() {
        let buttons = [button4, button5, button6]
        buttons.forEach { button in
            let isSelected = button.tag == selectedLength
            UIView.animate(withDuration: 0.3) {
                button.backgroundColor = isSelected ? .systemOrange : .white
                button.setTitleColor(isSelected ? .white : .black, for: .normal)
                button.transform = isSelected ? CGAffineTransform(scaleX: 1.1, y: 1.1) : .identity
            }
        }
    }
    
    // MARK: - Görsel Kurulumlar
        private func setupBackground() {
            backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
            backgroundImageView.image = UIImage(named: "bingo")
            backgroundImageView.contentMode = .scaleAspectFill
            view.addSubview(backgroundImageView)
            
            dimOverlayView.translatesAutoresizingMaskIntoConstraints = false
            dimOverlayView.backgroundColor = UIColor.black.withAlphaComponent(0.25)
            view.addSubview(dimOverlayView)
            
            NSLayoutConstraint.activate([
                backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
                backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                
                dimOverlayView.topAnchor.constraint(equalTo: view.topAnchor),
                dimOverlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                dimOverlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                dimOverlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
            ])
        }

    private func setupLogo() {
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.image = UIImage(named: "logo")
        logoImageView.contentMode = .scaleAspectFit
        view.addSubview(logoImageView)
        
        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            logoImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            
            logoImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9),
            
            logoImageView.heightAnchor.constraint(equalToConstant: 500)
        ])
    }

        private func setupPlayButton() {
            playButton.translatesAutoresizingMaskIntoConstraints = false
            playButton.setTitle("PLAY", for: .normal)
            playButton.titleLabel?.font = .systemFont(ofSize: 30, weight: .black)
            playButton.backgroundColor = .systemYellow
            playButton.setTitleColor(.white, for: .normal)
            playButton.layer.cornerRadius = 28
            playButton.addTarget(self, action: #selector(playTapped), for: .touchUpInside)
            view.addSubview(playButton)
            
            NSLayoutConstraint.activate([
                playButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                playButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
                playButton.widthAnchor.constraint(equalToConstant: 200),
                playButton.heightAnchor.constraint(equalToConstant: 56)
            ])
        }
    
    // MARK: - Daily Helpers
    private func hasPlayedDailyToday() -> Bool {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())
        return UserDefaults.standard.string(forKey: dailyPlayedDateKey) == today
    }
    
    private func showDailyLockedAlert() {
        let alert = UIAlertController(
            title: "Daily kilitli",
            message: "Günün kelimesini zaten oynadın. Yarın tekrar deneyebilirsin.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Tamam", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - Helper Types
enum ModeType: Int {
    case classic = 0, timed = 1, daily = 2
}
