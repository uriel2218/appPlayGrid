//
//  HomeCells.swift
//  PlayGrid
//

import UIKit

// MARK: - Colores de la app (Color.xcassets)

extension UIColor {
    static let pgPrimary = UIColor(named: "primary") ?? .systemTeal
    static let pgSecondary = UIColor(named: "secondary") ?? .systemOrange
    static let pgOptional = UIColor(named: "opcional") ?? .systemGreen
    static let pgNavy = UIColor(named: "secondaryBackground") ?? .systemBlue
    static let pgBackground = UIColor(named: "mainBackground") ?? .systemBackground
}

extension Genre {
    var coverColors: [UIColor] {
        switch self {
        case .action: return [.pgSecondary, .systemRed]
        case .adventure: return [.pgOptional, .systemTeal]
        case .sports: return [.pgPrimary, .pgNavy]
        case .racing: return [.systemRed, .pgSecondary]
        case .rpg: return [.systemPurple, .pgNavy]
        case .strategy: return [.pgNavy, .systemIndigo]
        }
    }
}

// MARK: - Portada (degradado + ícono)

final class GameCoverView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let iconView = UIImageView()

    var iconPointSize: CGFloat = 44 {
        didSet { iconView.preferredSymbolConfiguration = .init(pointSize: iconPointSize, weight: .bold) }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(gradientLayer, at: 0)

        iconView.tintColor = UIColor.white.withAlphaComponent(0.9)
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = .init(pointSize: iconPointSize, weight: .bold)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(iconView)
        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }

    func configure(with game: Game) {
        gradientLayer.colors = game.genre.coverColors.map { $0.cgColor }
        iconView.image = UIImage(systemName: game.symbolName) ?? UIImage(systemName: "gamecontroller.fill")
    }
}

// MARK: - Etiqueta de descuento

final class DiscountBadge: UILabel {
    override init(frame: CGRect) {
        super.init(frame: frame)
        font = .systemFont(ofSize: 12, weight: .heavy)
        textColor = .white
        backgroundColor = .pgOptional
        textAlignment = .center
        layer.cornerRadius = 6
        clipsToBounds = true
        translatesAutoresizingMaskIntoConstraints = false
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + 12, height: size.height + 6)
    }

    func configure(discount: Int?) {
        if let discount {
            text = "-\(discount)%"
            isHidden = false
        } else {
            isHidden = true
        }
    }
}

// MARK: - Categoría (chip)

final class CategoryCell: UICollectionViewCell {
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = 18
        contentView.layer.borderWidth = 1
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private var isChipSelected = false

    func configure(with item: CategoryItem) {
        titleLabel.text = item.category.title
        isChipSelected = item.isSelected
        applyColors()
    }

    private func applyColors() {
        titleLabel.textColor = isChipSelected ? .white : .label
        contentView.backgroundColor = isChipSelected ? .pgNavy : .clear
        // Los CGColor no cambian solos con el modo oscuro, por eso se resuelven aquí.
        let border = isChipSelected ? UIColor.pgNavy : UIColor.separator
        contentView.layer.borderColor = border.resolvedColor(with: traitCollection).cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyColors()
    }
}

// MARK: - Destacado (banner grande)

final class FeaturedGameCell: UICollectionViewCell {
    private let coverView = GameCoverView()
    private let shadeLayer = CAGradientLayer()
    private let shadeView = UIView()
    private let badge = DiscountBadge()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let priceLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = 20
        contentView.clipsToBounds = true

        coverView.iconPointSize = 72

        shadeLayer.colors = [UIColor.clear.cgColor, UIColor.black.withAlphaComponent(0.65).cgColor]
        shadeLayer.locations = [0.35, 1]
        shadeView.layer.addSublayer(shadeLayer)

        titleLabel.font = .systemFont(ofSize: 24, weight: .heavy)
        titleLabel.textColor = .white
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.85)
        priceLabel.font = .systemFont(ofSize: 18, weight: .bold)
        priceLabel.textColor = .white
        priceLabel.setContentHuggingPriority(.required, for: .horizontal)

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let bottomStack = UIStackView(arrangedSubviews: [textStack, priceLabel])
        bottomStack.alignment = .lastBaseline
        bottomStack.spacing = 8

        [coverView, shadeView, badge, bottomStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            coverView.topAnchor.constraint(equalTo: contentView.topAnchor),
            coverView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            coverView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            coverView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            shadeView.topAnchor.constraint(equalTo: contentView.topAnchor),
            shadeView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            shadeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            shadeView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            badge.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            badge.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),

            bottomStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            bottomStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            bottomStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        shadeLayer.frame = shadeView.bounds
    }

    func configure(with game: Game) {
        coverView.configure(with: game)
        badge.configure(discount: game.discountPercent)
        titleLabel.text = game.title
        subtitleLabel.text = "\(game.platform.rawValue) · \(game.genre.rawValue)"
        priceLabel.text = game.formattedPrice
    }
}

// MARK: - Tarjeta de juego (cuadrícula)

final class GameCardCell: UICollectionViewCell {
    private let coverView = GameCoverView()
    private let badge = DiscountBadge()
    private let titleLabel = UILabel()
    private let infoLabel = UILabel()
    private let priceLabel = UILabel()
    private let originalPriceLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .secondarySystemGroupedBackground
        contentView.layer.cornerRadius = 16
        contentView.clipsToBounds = true

        titleLabel.font = .systemFont(ofSize: 16, weight: .bold)
        titleLabel.numberOfLines = 2
        infoLabel.font = .systemFont(ofSize: 13)
        infoLabel.textColor = .secondaryLabel
        priceLabel.font = .systemFont(ofSize: 16, weight: .heavy)
        priceLabel.textColor = .pgNavy
        originalPriceLabel.font = .systemFont(ofSize: 12)
        originalPriceLabel.textColor = .tertiaryLabel

        let priceStack = UIStackView(arrangedSubviews: [priceLabel, originalPriceLabel, UIView()])
        priceStack.spacing = 6
        priceStack.alignment = .firstBaseline

        let textStack = UIStackView(arrangedSubviews: [titleLabel, infoLabel, priceStack])
        textStack.axis = .vertical
        textStack.spacing = 4

        [coverView, badge, textStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            coverView.topAnchor.constraint(equalTo: contentView.topAnchor),
            coverView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            coverView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            coverView.heightAnchor.constraint(equalTo: contentView.heightAnchor, multiplier: 0.55),

            badge.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            badge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),

            textStack.topAnchor.constraint(equalTo: coverView.bottomAnchor, constant: 10),
            textStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            textStack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with game: Game) {
        coverView.configure(with: game)
        badge.configure(discount: game.discountPercent)
        titleLabel.text = game.title
        infoLabel.text = "\(game.platform.rawValue) · ★ \(game.formattedRating)"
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

// MARK: - Encabezado de sección

final class SectionHeaderView: UICollectionReusableView {
    let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
