//
//  GameTopBarView.swift
//  Lingo
//
//  Created by İlayda Çelikkaya on 24.01.2026.
//

import Foundation
import UIKit

protocol GameTopBarDelegate: AnyObject {
    func didTapBack()
    func didTapReset()
}

final class GameTopBarView: UIView{
    
    weak var delegate : GameTopBarDelegate?

    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "BINGO"
        label.font = .systemFont(ofSize: 24, weight: .black)
        label.textColor = .systemOrange
        label.textAlignment = .center
        return label
    }()
    
    private func createActionButton(imageName: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: imageName), for: .normal)
        
        button.tintColor = .systemGray
        button.backgroundColor = UIColor.systemGray6 
        
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    private lazy var backButton = createActionButton(imageName: "chevron.left",
                                                        action: #selector(handleBackTap))
    
    private lazy var resetButton = createActionButton(imageName: "arrow.counterclockwise",
                                                           action: #selector(handleResetTap))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupLayout()
    }
    
    
    required override init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .white.withAlphaComponent(0.8)
        layer.cornerRadius = 16
        
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        
        layer.borderWidth = 1
        layer.borderColor = UIColor.systemGray6.cgColor
    }
    
    private func setupLayout() {
        backButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        resetButton.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(backButton)
        addSubview(titleLabel)
        addSubview(resetButton)
        
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            backButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 32),
            backButton.heightAnchor.constraint(equalToConstant: 32),
            
            resetButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            resetButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            resetButton.widthAnchor.constraint(equalToConstant: 32),
            resetButton.heightAnchor.constraint(equalToConstant: 32),
            
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    // MARK: - Public Methods
    func setTitle(_ text: String) {
        titleLabel.text = text
    }
    
    func setTitleColor(_ color: UIColor) {
        titleLabel.textColor = color
    }
    
    func setResetVisible(_ visible: Bool) {
        resetButton.isHidden = !visible
        resetButton.isEnabled = visible
    }
    
    @objc private func handleBackTap() {
            delegate?.didTapBack()
        }
        
        @objc private func handleResetTap() {
            delegate?.didTapReset()
        }

}

