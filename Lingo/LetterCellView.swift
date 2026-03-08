import UIKit

final class LetterCellView: UIView {
    
    private let label = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("Storyboard is not supported")
    }
    
    private func setupUI() {
        layer.cornerRadius = 6
        layer.borderWidth = 2
        layer.borderColor = UIColor.systemGray4.cgColor
        
        backgroundColor = UIColor(red: 25/255, green: 35/255, blue: 65/255, alpha: 1)
        
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 30, weight: .black)
        label.textColor = .white 
        label.textAlignment = .center
        addSubview(label)
        
    
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            self.heightAnchor.constraint(equalTo: self.widthAnchor)
        ])
    }
    
    // MARK: - Helper Methods
    
    func setLetter(_ char: Character?) {
        label.text = char.map { String($0).uppercased() } ?? ""
        
        UIView.animate(withDuration: 0.1) {
            self.layer.borderColor = char != nil ? UIColor.systemGray2.cgColor : UIColor.systemGray4.cgColor
            if char != nil {
                self.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            }
        } completion: { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = .identity
            }
        }
    }
    
    func resetAppearance() {
        backgroundColor = .clear
        layer.borderColor = UIColor.systemGray4.cgColor
        label.text = ""
        transform = .identity
    }

    func setState(_ state: LetterState) {
        UIView.transition(with: self, duration: 0.5, options: .transitionFlipFromTop) {
            switch state {
            case .correct:
                self.backgroundColor = .systemGreen
                self.layer.borderColor = UIColor.systemGreen.cgColor
            case .present:
                self.backgroundColor = .systemOrange
                self.layer.borderColor = UIColor.systemOrange.cgColor
            case .absent:
                self.backgroundColor = .systemGray
                self.layer.borderColor = UIColor.systemGray.cgColor
            }
        }
    }}
