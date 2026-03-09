//
//  GameResultViewController.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 23.01.2026.
//

import Foundation
import UIKit

class GameResultViewController: UIViewController {
    
    var onRestart: (() -> Void)?
    
    private let isWin: Bool
    private let answer: String
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 24
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.15
        view.layer.shadowOffset = CGSize(width: 0, height: 8)
        view.layer.shadowRadius = 20
        return view
    }()
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.distribution = .fill
        return stack
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        return label
    }()
    
    private lazy var wordTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Correct Word"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private lazy var wordLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private lazy var meaningTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Word definition"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private lazy var meaningLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var newGameButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Play Again", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        button.addTarget(self, action: #selector(restartTapped), for: .touchUpInside)
        return button
    }()
    
    private let definition: String


    init(isWin: Bool, answer: String,definition:String) {
        self.isWin = isWin
        self.answer = answer
        self.definition=definition
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        UIView.animate(withDuration: 0.3,
                       delay: 0,
                       usingSpringWithDamping: 0.7,
                       initialSpringVelocity: 0.5) {
            self.cardView.transform = .identity
            self.cardView.alpha = 1
        }
    }


    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor.black.withAlphaComponent(0.6)

        setupView()
        setupLayout()
        configure()
    }
    
    private func setupView() {
        view.addSubview(cardView)
        cardView.addSubview(stackView)

        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(wordTitleLabel)
        stackView.addArrangedSubview(wordLabel)
        stackView.addArrangedSubview(meaningTitleLabel)
        stackView.addArrangedSubview(meaningLabel)
        stackView.addArrangedSubview(newGameButton)
    }
    
    private func configure() {
        wordLabel.text = answer.uppercased()
        meaningLabel.text = definition

        configureResultState()
    }
    
    private func configureResultState() {
        if isWin {
            titleLabel.text = "Great Job!"
            cardView.layer.borderColor = UIColor.systemGreen.cgColor
        } else {
            titleLabel.text = "Game Over"
            cardView.layer.borderColor = UIColor.systemRed.cgColor
        }

        cardView.layer.borderWidth = 2
    }
    
    private func setupLayout() {

        cardView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            cardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView.widthAnchor.constraint(equalToConstant: 300),

            stackView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
            stackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24)
        ])
    }
    @objc private func restartTapped() {
        dismiss(animated: true)
        onRestart?()
    }

}
