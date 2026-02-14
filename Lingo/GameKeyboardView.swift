//
//  GameKeyboardView.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 13.02.2026.
//

import UIKit
protocol GameKeyboardDelegate: AnyObject {//anyobject ile sadece class kullanabilir
    //kim kullanıyorsa şu fonksiyonları kullanmalı
    func keyboardDidTapLetter(_ letter: Character)
    func keyboardDidTapDelete()
    func keyboardDidTapEnter()
}
final class GameKeyboardView: UIView {
    private var keysDictionary: [Character: UIButton] = [:]

    weak var delegate: GameKeyboardDelegate?
    
    private let mainStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let rows = [
        ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
        ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
        ["ENTER", "Z", "X", "C", "V", "B", "N", "M", "DEL"]
    ]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(mainStackView)
        
        // StackView'ı ekrana sabitle (Auto Layout)
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: topAnchor),
            mainStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            mainStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            mainStackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        createButtons()
    }
    func resetKeyboard() {
        for button in keysDictionary.values {
            UIView.animate(withDuration: 0.3) {
                button.backgroundColor = .systemGray4
                button.setTitleColor(.label, for: .normal)
            }
        }
    }
    
    func updateKeyColor(letter: Character, state: LetterState) {
        let uppercasedLetter = Character(String(letter).uppercased(with: Locale(identifier: "tr")))
        
        guard let button = keysDictionary[uppercasedLetter] else {
            print("HATA: \(uppercasedLetter) için buton bulunamadı!")
            return
        }
        
        let color: UIColor
        switch state {
        case .correct: color = .systemGreen
        case .present: color = .systemOrange
        case .absent:  color = .systemGray
        }
        
        if button.backgroundColor != .systemGreen {
            UIView.animate(withDuration: 0.3) {
                button.backgroundColor = color
                button.setTitleColor(.white, for: .normal)
            }
        }
    }
    
    private func createButtons() {
        for row in rows {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 4
            rowStack.distribution = .fillProportionally
            
            for key in row {
                let button = UIButton(type: .system)
                button.setTitle(key, for: .normal)
                button.backgroundColor = .systemGray4
                button.setTitleColor(.label, for: .normal)
                button.layer.cornerRadius = 4
                button.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
                if let char = key.first, key.count == 1 {
                    keysDictionary[char] = button
                }
                button.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
                
                rowStack.addArrangedSubview(button)
            }
            mainStackView.addArrangedSubview(rowStack)
        }
    }
    
    @objc private func keyTapped(_ sender: UIButton) {
        guard let title = sender.currentTitle else { return }
        
        if title == "ENTER" {
            delegate?.keyboardDidTapEnter()
        } else if title == "DEL" {
            delegate?.keyboardDidTapDelete()
        } else {
            delegate?.keyboardDidTapLetter(title.first!)
        }
    }
}

