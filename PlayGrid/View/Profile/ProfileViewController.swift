//
//  ProfileViewController.swift
//  PlayGrid
//

import UIKit

final class ProfileViewController: UIViewController {
    private let presenter: ProfilePresenter

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let refreshControl = UIRefreshControl()

    private let avatarLabel = UILabel()
    private let fullNameLabel = UILabel()
    private let userNameLabel = UILabel()
    private let emailValueLabel = UILabel()
    private let phoneValueLabel = UILabel()
    private let bornDateValueLabel = UILabel()
    private let genreValueLabel = UILabel()
    private let editButton = UIButton(type: .system)
    private let logoutButton = UIButton(type: .system)

    private let ordersStack = UIStackView()
    private let ordersEmptyLabel = UILabel()

    init(presenter: ProfilePresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Perfil"
        view.backgroundColor = .pgBackground
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always

        setupUI()
        presenter.view = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        presenter.viewWillAppear()
    }

    // MARK: - UI Setup

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16)
        ])

        contentStack.addArrangedSubview(makeProfileCard())
        contentStack.addArrangedSubview(makeOrdersSection())
        contentStack.addArrangedSubview(makeLogoutButton())
    }

    private func makeProfileCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 16

        avatarLabel.font = .systemFont(ofSize: 28, weight: .bold)
        avatarLabel.textColor = .white
        avatarLabel.backgroundColor = .pgNavy
        avatarLabel.textAlignment = .center
        avatarLabel.layer.cornerRadius = 36
        avatarLabel.clipsToBounds = true
        avatarLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            avatarLabel.widthAnchor.constraint(equalToConstant: 72),
            avatarLabel.heightAnchor.constraint(equalToConstant: 72)
        ])

        fullNameLabel.font = .systemFont(ofSize: 22, weight: .bold)
        fullNameLabel.textColor = .label
        fullNameLabel.numberOfLines = 0

        userNameLabel.font = .systemFont(ofSize: 15, weight: .medium)
        userNameLabel.textColor = .pgPrimary

        let headerTextStack = UIStackView(arrangedSubviews: [fullNameLabel, userNameLabel])
        headerTextStack.axis = .vertical
        headerTextStack.spacing = 4

        let headerRow = UIStackView(arrangedSubviews: [avatarLabel, headerTextStack])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        headerRow.spacing = 14

        let detailsStack = UIStackView(arrangedSubviews: [
            makeInfoRow(title: "Correo", valueLabel: emailValueLabel),
            makeInfoRow(title: "Teléfono", valueLabel: phoneValueLabel),
            makeInfoRow(title: "Nacimiento", valueLabel: bornDateValueLabel),
            makeInfoRow(title: "Género", valueLabel: genreValueLabel)
        ])
        detailsStack.axis = .vertical
        detailsStack.spacing = 10

        var editConfig = UIButton.Configuration.filled()
        editConfig.title = "Editar información"
        editConfig.image = UIImage(systemName: "pencil")
        editConfig.imagePadding = 8
        editConfig.baseBackgroundColor = .pgNavy
        editConfig.baseForegroundColor = .white
        editConfig.cornerStyle = .medium
        editConfig.contentInsets = .init(top: 12, leading: 16, bottom: 12, trailing: 16)
        editButton.configuration = editConfig
        editButton.addAction(UIAction { [weak self] _ in
            self?.presenter.didTapEditProfile()
        }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [headerRow, makeSeparator(), detailsStack, editButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16)
        ])

        return card
    }

    private func makeOrdersSection() -> UIView {
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 12

        let sectionTitle = UILabel()
        sectionTitle.text = "Mis compras"
        sectionTitle.font = .systemFont(ofSize: 20, weight: .bold)
        sectionTitle.textColor = .label

        ordersStack.axis = .vertical
        ordersStack.spacing = 10

        ordersEmptyLabel.text = "Aún no tienes compras registradas.\nAgrega videojuegos al carrito para realizar tu primera compra."
        ordersEmptyLabel.font = .systemFont(ofSize: 14)
        ordersEmptyLabel.textColor = .secondaryLabel
        ordersEmptyLabel.textAlignment = .center
        ordersEmptyLabel.numberOfLines = 0

        container.addArrangedSubview(sectionTitle)
        container.addArrangedSubview(ordersStack)
        container.addArrangedSubview(ordersEmptyLabel)
        return container
    }

    private func makeLogoutButton() -> UIView {
        var config = UIButton.Configuration.tinted()
        config.title = "Cerrar sesión"
        config.image = UIImage(systemName: "rectangle.portrait.and.arrow.right")
        config.imagePadding = 8
        config.baseBackgroundColor = .systemRed
        config.baseForegroundColor = .systemRed
        config.cornerStyle = .medium
        config.contentInsets = .init(top: 14, leading: 16, bottom: 14, trailing: 16)
        logoutButton.configuration = config
        logoutButton.addAction(UIAction { [weak self] _ in
            self?.confirmLogout()
        }, for: .touchUpInside)
        return logoutButton
    }

    private func makeInfoRow(title: String, valueLabel: UILabel) -> UIStackView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = .secondaryLabel

        valueLabel.font = .systemFont(ofSize: 15, weight: .regular)
        valueLabel.textColor = .label
        valueLabel.textAlignment = .right
        valueLabel.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        row.axis = .horizontal
        row.spacing = 12
        row.distribution = .fill
        titleLabel.setContentHuggingPriority(.required, for: .horizontal)
        return row
    }

    private func makeSeparator() -> UIView {
        let view = UIView()
        view.backgroundColor = .separator
        view.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale).isActive = true
        return view
    }

    private func makeOrderCard(for order: Order) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 12

        let numberLabel = UILabel()
        numberLabel.text = order.orderNumber
        numberLabel.font = .systemFont(ofSize: 15, weight: .bold)
        numberLabel.textColor = .label

        let totalLabel = UILabel()
        totalLabel.text = Game.format(order.total)
        totalLabel.font = .systemFont(ofSize: 15, weight: .bold)
        totalLabel.textColor = .pgPrimary

        let topRow = UIStackView(arrangedSubviews: [numberLabel, totalLabel])
        topRow.axis = .horizontal
        topRow.distribution = .equalSpacing

        let titles = order.items.map(\.title).joined(separator: ", ")
        let gamesLabel = UILabel()
        gamesLabel.text = titles.isEmpty ? "\(order.items.count) videojuegos" : titles
        gamesLabel.font = .systemFont(ofSize: 14)
        gamesLabel.textColor = .secondaryLabel
        gamesLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [topRow, gamesLabel])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14)
        ])

        return card
    }

    @objc private func handleRefresh() {
        presenter.didPullToRefresh()
    }

    private func confirmLogout() {
        let alert = UIAlertController(
            title: "Cerrar sesión",
            message: "¿Estás seguro de que deseas salir de tu cuenta?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Cerrar sesión", style: .destructive) { [weak self] _ in
            self?.presenter.didConfirmLogout()
        })
        present(alert, animated: true)
    }
}

// MARK: - ProfileView

extension ProfileViewController: ProfileView {
    func display(_ viewModel: ProfileViewModel) {
        avatarLabel.text = viewModel.initials
        fullNameLabel.text = viewModel.fullName
        userNameLabel.text = viewModel.userNameText
        emailValueLabel.text = viewModel.email
        phoneValueLabel.text = viewModel.phone
        bornDateValueLabel.text = viewModel.bornDate
        genreValueLabel.text = viewModel.genreText

        ordersStack.arrangedSubviews.forEach {
            ordersStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        for order in viewModel.orders {
            ordersStack.addArrangedSubview(makeOrderCard(for: order))
        }

        ordersEmptyLabel.isHidden = !viewModel.orders.isEmpty
    }

    func setLoading(_ isLoading: Bool) {
        if isLoading {
            showLoader()
        } else {
            hideLoader()
            if refreshControl.isRefreshing {
                refreshControl.endRefreshing()
            }
        }
    }

    func showError(message: String) {
        let alert = UIAlertController(title: "Aviso", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}
