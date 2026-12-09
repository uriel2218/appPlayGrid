//
//  CartItemCell.swift
//  PlayGrid
//

import UIKit

final class CartItemCell: UITableViewCell {
    static let reuseIdentifier = "CartItemCell"

    var onRemove: (() -> Void)?

    private let coverView = GameCoverView()
    private let titleLabel = UILabel()
    private let infoLabel = UILabel()
    private let priceLabel = UILabel()
    private let originalPriceLabel = UILabel()
    private let removeButton = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        coverView.iconPointSize = 26
        coverView.layer.cornerRadius = 12

        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.numberOfLines = 2
        infoLabel.font = .systemFont(ofSize: 13)
        infoLabel.textColor = .secondaryLabel
        priceLabel.font = .systemFont(ofSize: 16, weight: .heavy)
        priceLabel.textColor = .pgNavy
        originalPriceLabel.font = .systemFont(ofSize: 12)
        originalPriceLabel.textColor = .tertiaryLabel

        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "trash")
        config.baseForegroundColor = .systemRed
        removeButton.configuration = config
        removeButton.accessibilityLabel = "Quitar del carrito"
        removeButton.addAction(UIAction { [weak self] _ in self?.onRemove?() }, for: .touchUpInside)
        removeButton.setContentHuggingPriority(.required, for: .horizontal)

        let priceRow = UIStackView(arrangedSubviews: [priceLabel, originalPriceLabel, UIView()])
        priceRow.spacing = 6
        priceRow.alignment = .firstBaseline

        let textStack = UIStackView(arrangedSubviews: [titleLabel, infoLabel, priceRow])
        textStack.axis = .vertical
        textStack.spacing = 3

        let row = UIStackView(arrangedSubviews: [coverView, textStack, removeButton])
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)

        NSLayoutConstraint.activate([
            coverView.widthAnchor.constraint(equalToConstant: 64),
            coverView.heightAnchor.constraint(equalToConstant: 64),

            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            row.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        onRemove = nil
    }

    func configure(with game: Game) {
        coverView.configure(with: game)
        titleLabel.text = game.title
        infoLabel.text = "\(game.platform.rawValue) · \(game.genre.rawValue) · Digital"
        priceLabel.text = game.formattedPrice

        if game.discountPercent != nil {
            originalPriceLabel.attributedText = NSAttributedString(
                string: game.formattedOriginalPrice,
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            )
            originalPriceLabel.isHidden = false
        } else {
            originalPriceLabel.attributedText = nil
            originalPriceLabel.isHidden = true
        }
    }
}
