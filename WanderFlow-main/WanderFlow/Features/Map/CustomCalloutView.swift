import UIKit
import CoreLocation

protocol CustomCalloutViewDelegate: AnyObject {
    func didTapDetailsButton(for identifier: String)
}

class CustomCalloutView: UIView {
    
    weak var delegate: CustomCalloutViewDelegate?
    private var identifier: String = ""
    
    private let backgroundView: UIVisualEffectView = {
        let blurEffect = UIBlurEffect(style: .systemMaterial)
        let view = UIVisualEffectView(effect: blurEffect)
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemYellow
        label.font = UIFont.preferredFont(forTextStyle: .caption1)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let coverImageView: UIImageView = {
        let view = UIImageView()
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        view.backgroundColor = .secondarySystemBackground
        view.contentMode = .scaleAspectFill
        return view
    }()
    
    private let detailsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("查看详情", for: .normal)
        button.setTitleColor(.systemBlue, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(forTextStyle: .callout)
        button.titleLabel?.adjustsFontForContentSizeCategory = true
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 10, bottom: 8, right: 10)
        return button
    }()
    
    private let contentStack = UIStackView()
    private let textStack = UIStackView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        addSubview(backgroundView)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        let content = backgroundView.contentView
        content.layoutMargins = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        
        contentStack.axis = .horizontal
        contentStack.alignment = .center
        contentStack.spacing = 12
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.alignment = .leading
        
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(subtitleLabel)
        textStack.addArrangedSubview(ratingLabel)
        textStack.addArrangedSubview(detailsButton)
        
        content.addSubview(contentStack)
        contentStack.addArrangedSubview(coverImageView)
        contentStack.addArrangedSubview(textStack)
        
        coverImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            coverImageView.widthAnchor.constraint(equalToConstant: 64),
            coverImageView.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        detailsButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        
        NSLayoutConstraint.activate([
            contentStack.leadingAnchor.constraint(equalTo: content.layoutMarginsGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: content.layoutMarginsGuide.trailingAnchor),
            contentStack.topAnchor.constraint(equalTo: content.layoutMarginsGuide.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: content.layoutMarginsGuide.bottomAnchor)
        ])
        
        detailsButton.addTarget(self, action: #selector(detailsTapped), for: .touchUpInside)
        updateStyle()
    }
    
    func configure(title: String, subtitle: String, rating: String, image: UIImage?, identifier: String) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        ratingLabel.text = rating
        coverImageView.image = image
        self.identifier = identifier
        detailsButton.accessibilityLabel = "查看\(title)详情"
    }
    
    @objc private func detailsTapped() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        delegate?.didTapDetailsButton(for: identifier)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.userInterfaceStyle != traitCollection.userInterfaceStyle {
            updateStyle()
        }
    }
    
    private func updateStyle() {
        backgroundView.effect = UIBlurEffect(style: .systemMaterial)
        backgroundView.contentView.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.6)
    }
}
