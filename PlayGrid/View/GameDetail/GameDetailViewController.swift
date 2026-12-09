//
//  GameDetailViewController.swift
//  PlayGrid
//

import UIKit

final class GameDetailViewController: UIViewController {
    private let presenter: GameDetailPresenter

    private let scrollView = UIScrollView()
    private let coverView = GameCoverView()
    private let badge = DiscountBadge()
    private let infoLabel = UILabel()
    private let titleLabel = UILabel()
    private let ratingLabel = UILabel()
    private let priceLabel = UILabel()
    private let originalPriceLabel = UILabel()
    private let summaryLabel = UILabel()
    private let detailsStack = UIStackView()
    private let bottomBar = UIView()
    private let cartActionButton = UIButton(type: .system)
    private var cartBarButton: UIBarButtonItem!

    init(presenter: GameDetailPresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .pgBackground
        navigationItem.largeTitleDisplayMode = .never

        cartBarButton = UIBarButtonItem.cartButton { [weak self] in self?.presenter.didTapCart() }
        navigationItem.rightBarButtonItem = cartBarButton

        setupLayout()

        presenter.view = self
        presenter.viewDidLoad()
    }

    // MARK: - Layout

    private func setupLayout() {
        coverView.iconPointSize = 96

        infoLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        infoLabel.textColor = .secondaryLabel

        titleLabel.font = .systemFont(ofSize: 28, weight: .heavy)
        titleLabel.numberOfLines = 0

        ratingLabel.font = .systemFont(ofSize: 15, weight: .medium)
        ratingLabel.textColor = .systemOrange

        priceLabel.font = .systemFont(ofSize: 28, weight: .heavy)
        priceLabel.textColor = .pgNavy
        originalPriceLabel.font = .systemFont(ofSize: 16)
        originalPriceLabel.textColor = .tertiaryLabel

        let priceRow = UIStackView(arrangedSubviews: [priceLabel, originalPriceLabel, UIView()])
        priceRow.spacing = 10
        priceRow.alignment = .firstBaseline

        let aboutTitle = UILabel()
        aboutTitle.text = "Acerca del juego"
        aboutTitle.font = .systemFont(ofSize: 20, weight: .bold)

        summaryLabel.font = .preferredFont(forTextStyle: .body)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.numberOfLines = 0

        detailsStack.axis = .vertical
        detailsStack.spacing = 10
        detailsStack.isLayoutMarginsRelativeArrangement = true
        detailsStack.directionalLayoutMargins = .init(top: 14, leading: 16, bottom: 14, trailing: 16)
        detailsStack.backgroundColor = .secondarySystemGroupedBackground
        detailsStack.layer.cornerRadius = 14

        let contentStack = UIStackView(arrangedSubviews: [
            infoLabel, titleLabel, ratingLabel, priceRow, aboutTitle, summaryLabel, detailsStack
        ])
        contentStack.axis = .vertical
        contentStack.spacing = 8
        contentStack.setCustomSpacing(4, after: infoLabel)
        contentStack.setCustomSpacing(16, after: ratingLabel)
        contentStack.setCustomSpacing(28, after: priceRow)
        contentStack.setCustomSpacing(24, after: summaryLabel)

        // Barra inferior con el botón principal
        bottomBar.backgroundColor = .pgBackground
        let divider = UIView()
        divider.backgroundColor = .separator

        cartActionButton.addAction(UIAction { [weak self] _ in self?.presenter.didTapCartAction() },
                                   for: .touchUpInside)

        scrollView.alwaysBounceVertical = true

        [scrollView, bottomBar].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        [coverView, badge, contentStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            scrollView.addSubview($0)
        }
        [divider, cartActionButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            bottomBar.addSubview($0)
        }

        let content = scrollView.contentLayoutGuide
        let frame = scrollView.frameLayoutGuide

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),

            coverView.topAnchor.constraint(equalTo: content.topAnchor),
            coverView.leadingAnchor.constraint(equalTo: frame.leadingAnchor),
            coverView.trailingAnchor.constraint(equalTo: frame.trailingAnchor),
            coverView.heightAnchor.constraint(equalToConstant: 280),

            badge.bottomAnchor.constraint(equalTo: coverView.bottomAnchor, constant: -16),
            badge.trailingAnchor.constraint(equalTo: coverView.trailingAnchor, constant: -16),

            contentStack.topAnchor.constraint(equalTo: coverView.bottomAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: frame.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: frame.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),

            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            divider.topAnchor.constraint(equalTo: bottomBar.topAnchor),
            divider.leadingAnchor.constraint(equalTo: bottomBar.leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor),
            divider.heightAnchor.constraint(equalToConstant: 0.5),

            cartActionButton.topAnchor.constraint(equalTo: bottomBar.topAnchor, constant: 12),
            cartActionButton.leadingAnchor.constraint(equalTo: bottomBar.leadingAnchor, constant: 20),
            cartActionButton.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor, constant: -20),
            cartActionButton.heightAnchor.constraint(equalToConstant: 52),
            cartActionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
    }

    private func makeDetailRow(title: String, value: String) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 15)
        titleLabel.textColor = .secondaryLabel

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        valueLabel.textAlignment = .right

        let row = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        row.distribution = .equalSpacing
        return row
    }

    private func makeCartButtonConfiguration(for viewModel: GameDetailViewModel) -> UIButton.Configuration {
        var config: UIButton.Configuration = viewModel.isInCart ? .tinted() : .filled()
        config.baseBackgroundColor = viewModel.isInCart ? .systemRed : .pgNavy
        config.baseForegroundColor = viewModel.isInCart ? .systemRed : .white
        config.cornerStyle = .large
        config.image = UIImage(systemName: viewModel.isInCart ? "trash" : "cart.badge.plus")
        config.imagePadding = 8
        var title = AttributedString(viewModel.cartButtonTitle)
        title.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        config.attributedTitle = title
        return config
    }
}

// MARK: - GameDetailView

extension GameDetailViewController: GameDetailView {
    func display(_ viewModel: GameDetailViewModel) {
        let game = viewModel.game

        coverView.configure(with: game)
        badge.configure(discount: game.discountPercent)
        infoLabel.text = "\(game.platform.rawValue) · \(game.genre.rawValue)".uppercased()
        titleLabel.text = game.title
        ratingLabel.text = "★ \(game.formattedRating)  ·  Calificación de jugadores"
        priceLabel.text = game.formattedPrice
        summaryLabel.text = game.summary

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

        detailsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        detailsStack.addArrangedSubview(makeDetailRow(title: "Plataforma", value: game.platform.rawValue))
        detailsStack.addArrangedSubview(makeDetailRow(title: "Género", value: game.genre.rawValue))
        detailsStack.addArrangedSubview(makeDetailRow(title: "Formato", value: "Digital"))

        cartActionButton.configuration = makeCartButtonConfiguration(for: viewModel)
        cartBarButton.setCartCount(viewModel.cartCount)
    }

    func showAddedToCartFeedback() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
