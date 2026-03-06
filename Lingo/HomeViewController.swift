//
//  HomeViewController.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 30.01.2026.
//

import Foundation
import UIKit
final class HomeViewController:UIViewController{
    private let backgroundImageView = UIImageView() //duvar kagıdı
    private let dimOverlayView = UIView() //karartma perdesi
    private let logoImageView = UIImageView()
    private let playButton = UIButton(type: .system)
    
    private let classicButton = UIButton(type: .system)
    private let timedButton = UIButton(type: .system)
    private let dailyButton = UIButton(type: .system)
    private let button4 = UIButton(type: .system)
    private let button5 = UIButton(type: .system)
    private let button6 = UIButton(type: .system)

    private var selectedLength: Int = 5
    private var selectedMode: GameMode = .normal(wordLength: 5)
    private let modeStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    @objc private func modeSelected(_ sender: UIButton) {
        [classicButton, timedButton, dailyButton].forEach {
            $0.backgroundColor = .systemGray4
            $0.setTitleColor(.label, for: .normal)
        }
        
        sender.backgroundColor = .systemYellow
        sender.setTitleColor(.black, for: .normal)
        
        let isDaily = (sender == dailyButton)
        
        [button4, button5, button6].forEach {
            $0.isEnabled = !isDaily
            $0.alpha = isDaily ? 0.4 : 1.0 //dailyde harf secilmeyecek
        }
        
        if sender == classicButton {
            selectedMode = .normal(wordLength: selectedLength)
        }
        else if sender == timedButton {
            selectedMode = .timed(limit: 60, wordLength: selectedLength)
        }
        else if sender == dailyButton {
            selectedMode = .daily         }
    }
    
    var viewModel: GameViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupBackground()
        setupLogo()
        setupPlayButton()
        setupModeSelectionUI()
        setupLetterSelectionUI()
    }
    private func setupModeSelectionUI() {
        modeStackView.addArrangedSubview(classicButton)
        modeStackView.addArrangedSubview(timedButton)
        modeStackView.addArrangedSubview(dailyButton)
        
        classicButton.setTitle("CLASSIC", for: .normal)
        timedButton.setTitle("TIMED", for: .normal)
        dailyButton.setTitle("DAILY", for: .normal)
        
        [classicButton, timedButton, dailyButton].forEach {
            $0.backgroundColor = .systemGray4
            $0.layer.cornerRadius = 12
            $0.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
            $0.addTarget(self, action: #selector(modeSelected(_:)), for: .touchUpInside)
        }
        
        classicButton.backgroundColor = .systemYellow
        classicButton.setTitleColor(.black, for: .normal)
        view.addSubview(modeStackView)
        NSLayoutConstraint.activate([
            modeStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeStackView.bottomAnchor.constraint(equalTo: playButton.topAnchor, constant: -20),
            modeStackView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8),
            modeStackView.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    @objc private func playTapped() {
        let gameVC = ViewController()
        
        // Seçilen modu oyun ekranına aktar
        gameVC.gameMode = selectedMode
        
        gameVC.modalPresentationStyle = .fullScreen
        self.present(gameVC, animated: true)
    }
 

    private func setupPlayButton() {
        playButton.translatesAutoresizingMaskIntoConstraints = false
        playButton.setTitle("PLAY", for: .normal)
        playButton.titleLabel?.font = .systemFont(ofSize: 30, weight: .black)
        playButton.setTitleColor(.white, for: .normal)

        playButton.backgroundColor = UIColor.systemYellow
        playButton.layer.cornerRadius = 28

        playButton.layer.shadowColor = UIColor.black.cgColor
        playButton.layer.shadowOpacity = 0.4
        playButton.layer.shadowOffset = CGSize(width: 0, height: 6)
        playButton.layer.shadowRadius = 12

        view.addSubview(playButton)

        NSLayoutConstraint.activate([
            playButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            playButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
            playButton.widthAnchor.constraint(equalToConstant: 200),
            playButton.heightAnchor.constraint(equalToConstant: 56)
        ])
        playButton.addTarget(
            self,
            action: #selector(playTapped),
            for: .touchUpInside
        )

    }

    private func setupLogo() {
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.image = UIImage(named: "logo_bingo")
        logoImageView.contentMode = .scaleAspectFit

        logoImageView.layer.shadowColor = UIColor.black.cgColor
        logoImageView.layer.shadowOpacity = 0.6
        logoImageView.layer.shadowOffset = CGSize(width: 0, height: 4)
        logoImageView.layer.shadowRadius = 10

        view.addSubview(logoImageView)

        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 100),
            logoImageView.widthAnchor.constraint(equalToConstant: 500),
            logoImageView.heightAnchor.constraint(equalToConstant: 150)
        ])
    }

    private func setupLetterSelectionUI() {
        let buttons = [button4, button5, button6]
        let lengths = ["4", "5", "6"]
        let subTitles = ["Letter\nWords", "Letter\nWords", "Letter\nWords"]

        for (index, button) in buttons.enumerated() {
            let fullTitle = "\(lengths[index])\n\(subTitles[index])"
            let attributedTitle = NSMutableAttributedString(string: fullTitle)
            
            attributedTitle.addAttribute(.font, value: UIFont.systemFont(ofSize: 32, weight: .black), range: NSRange(location: 0, length: 1))
            attributedTitle.addAttribute(.font, value: UIFont.systemFont(ofSize: 10, weight: .bold), range: NSRange(location: 2, length: subTitles[index].count))
            
            button.setAttributedTitle(attributedTitle, for: .normal)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
            
            button.backgroundColor = .white
            button.setTitleColor(.black, for: .normal)
            button.layer.cornerRadius = 15
            button.addTarget(self, action: #selector(letterLengthSelected(_:)), for: .touchUpInside)
        }

        let letterStack = UIStackView(arrangedSubviews: buttons)
        letterStack.axis = .horizontal
        letterStack.distribution = .fillEqually
        letterStack.spacing = 15
        letterStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(letterStack)
        
        NSLayoutConstraint.activate([
            letterStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            letterStack.bottomAnchor.constraint(equalTo: modeStackView.topAnchor, constant: -20),
            letterStack.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            letterStack.heightAnchor.constraint(equalToConstant: 80)
        ])
        
        updateLetterButtonColors(selectedButton: button5)
    }

    @objc private func letterLengthSelected(_ sender: UIButton) {
        if sender == button4 { selectedLength = 4 }
        else if sender == button5 { selectedLength = 5 }
        else if sender == button6 { selectedLength = 6 }
        
        updateLetterButtonColors(selectedButton: sender)
    }

    private func updateLetterButtonColors(selectedButton: UIButton) {
        [button4, button5, button6].forEach { button in
            UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.4, options: .curveEaseInOut) {
                if button == selectedButton {
                                button.backgroundColor = .systemOrange
                                button.setTitleColor(.white, for: .normal)
                                button.transform = CGAffineTransform(scaleX: 1.15, y: 1.15) // Büyütme efekti
                                
                                
                                button.layer.shadowOpacity = 0.3
                                button.layer.shadowOffset = CGSize(width: 0, height: 4)
                                button.layer.shadowRadius = 6
                            }
                else {
                                button.backgroundColor = .white
                                button.setTitleColor(.black, for: .normal)
                                button.transform = .identity 
                                button.layer.shadowOpacity = 0
                            }
                
            }
        }
        selectedButton.backgroundColor = .systemOrange
        selectedButton.setTitleColor(.white, for: .normal)
    }
    private func setupBackground() {
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.image = UIImage(named: "home_bg")
        backgroundImageView.contentMode = .scaleAspectFill

        view.addSubview(backgroundImageView)

        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        dimOverlayView.translatesAutoresizingMaskIntoConstraints = false
        dimOverlayView.backgroundColor = UIColor.black.withAlphaComponent(0.25)

        view.addSubview(dimOverlayView)

        NSLayoutConstraint.activate([
            dimOverlayView.topAnchor.constraint(equalTo: view.topAnchor),
            dimOverlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            dimOverlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimOverlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

    }
 
    
}


