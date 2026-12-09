//
//  CartViewController.swift
//  PlayGrid
//

import UIKit

final class CartViewController: UIViewController {
    private let presenter: CartPresenter

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var dataSource: UITableViewDiffableDataSource<Int, Game>!

    private let summaryView = UIView()
    private let subtotalTitleLabel = UILabel()
    private let subtotalValueLabel = UILabel()
    private let savingsRow = UIStackView()
    private let savingsValueLabel = UILabel()
    private let totalValueLabel = UILabel()
    private let checkoutButton = UIButton(type: .system)

    private let emptyView = UIStackView()

    init(presenter: CartPresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Carrito"
        view.backgroundColor = .pgBackground
        navigationItem.largeTitleDisplayMode = .never

        setupTableView()
        setupSummary()
        setupEmptyView()
        setupDataSource()

        presenter.view = self
        presenter.viewDidLoad()
    }

    // MARK: - Setup

    private func setupTableView() {
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.register(CartItemCell.self, forCellReuseIdentifier: CartItemCell.reuseIdentifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
    }

    private func makeSummaryRow(title: UILabel, value: UILabel) -> UIStackView {
        let row = UIStackView(arrangedSubviews: [title, value])
        row.distribution = .equalSpacing
        return row
    }

    private func setupSummary() {
        summaryView.backgroundColor = .secondarySystemGroupedBackground
        summaryView.layer.cornerRadius = 24
        summaryView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        summaryView.layer.shadowColor = UIColor.black.cgColor
        summaryView.layer.shadowOpacity = 0.08
        summaryView.layer.shadowRadius = 12
        summaryView.layer.shadowOffset = CGSize(width: 0, height: -4)
        summaryView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(summaryView)

        [subtotalTitleLabel, subtotalValueLabel].forEach {
            $0.font = .systemFont(ofSize: 15)
            $0.textColor = .secondaryLabel
        }

        let savingsTitleLabel = UILabel()
        savingsTitleLabel.text = "Descuentos"
        savingsTitleLabel.font = .systemFont(ofSize: 15)
        savingsTitleLabel.textColor = .secondaryLabel
        savingsValueLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        savingsValueLabel.textColor = .pgOptional
        savingsRow.addArrangedSubview(savingsTitleLabel)
        savingsRow.addArrangedSubview(savingsValueLabel)
        savingsRow.distribution = .equalSpacing

        let totalTitleLabel = UILabel()
        totalTitleLabel.text = "Total"
        totalTitleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        totalValueLabel.font = .systemFont(ofSize: 22, weight: .heavy)
        totalValueLabel.textColor = .pgNavy

        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = .pgNavy
        config.cornerStyle = .large
        config.image = UIImage(systemName: "creditcard")
        config.imagePadding = 8
        var title = AttributedString("Pagar")
        title.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        config.attributedTitle = title
        checkoutButton.configuration = config
        checkoutButton.addAction(UIAction { [weak self] _ in self?.presenter.didTapCheckout() },
                                 for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            makeSummaryRow(title: subtotalTitleLabel, value: subtotalValueLabel),
            savingsRow,
            makeSummaryRow(title: totalTitleLabel, value: totalValueLabel),
            checkoutButton
        ])
        stack.axis = .vertical
        stack.spacing = 8
        stack.setCustomSpacing(16, after: stack.arrangedSubviews[2])
        stack.translatesAutoresizingMaskIntoConstraints = false
        summaryView.addSubview(stack)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: summaryView.topAnchor),

            summaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            summaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            summaryView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: summaryView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: summaryView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: summaryView.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),

            checkoutButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    private func setupEmptyView() {
        let icon = UIImageView(image: UIImage(systemName: "cart"))
        icon.tintColor = .pgPrimary
        icon.preferredSymbolConfiguration = .init(pointSize: 64, weight: .semibold)

        let titleLabel = UILabel()
        titleLabel.text = "Tu carrito está vacío"
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Agrega juegos desde su página de detalle."
        subtitleLabel.font = .systemFont(ofSize: 15)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = .pgNavy
        config.cornerStyle = .capsule
        config.title = "Explorar juegos"
        config.contentInsets = .init(top: 12, leading: 24, bottom: 12, trailing: 24)
        let exploreButton = UIButton(configuration: config)
        exploreButton.addAction(UIAction { [weak self] _ in self?.presenter.didTapExplore() },
                                for: .touchUpInside)

        [icon, titleLabel, subtitleLabel, exploreButton].forEach { emptyView.addArrangedSubview($0) }
        emptyView.axis = .vertical
        emptyView.alignment = .center
        emptyView.spacing = 12
        emptyView.setCustomSpacing(24, after: subtitleLabel)
        emptyView.isHidden = true
        emptyView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyView)

        NSLayoutConstraint.activate([
            emptyView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    private func setupDataSource() {
        dataSource = UITableViewDiffableDataSource<Int, Game>(tableView: tableView) { [weak self] tableView, indexPath, game in
            let cell = tableView.dequeueReusableCell(withIdentifier: CartItemCell.reuseIdentifier,
                                                     for: indexPath) as! CartItemCell
            cell.configure(with: game)
            cell.onRemove = { self?.presenter.didTapRemove(game) }
            return cell
        }
        dataSource.defaultRowAnimation = .fade
    }
}

// MARK: - CartView

extension CartViewController: CartView {
    func display(_ viewModel: CartViewModel) {
        var snapshot = NSDiffableDataSourceSnapshot<Int, Game>()
        snapshot.appendSections([0])
        snapshot.appendItems(viewModel.games)
        dataSource.apply(snapshot, animatingDifferences: view.window != nil)

        subtotalTitleLabel.text = "Subtotal (\(viewModel.itemsCountText))"
        subtotalValueLabel.text = viewModel.subtotalText
        savingsValueLabel.text = viewModel.savingsText
        savingsRow.isHidden = viewModel.savingsText == nil
        totalValueLabel.text = viewModel.totalText

        emptyView.isHidden = !viewModel.isEmpty
        tableView.isHidden = viewModel.isEmpty
        summaryView.isHidden = viewModel.isEmpty
    }

    func setLoading(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }

    func showOrderConfirmation(order: Order) {
        let countText = order.items.count == 1 ? "1 videojuego" : "\(order.items.count) videojuegos"
        let totalFormatted = Game.format(order.total)
        let alert = UIAlertController(
            title: "¡Compra realizada!",
            message: "Orden \(order.orderNumber)\n\(countText) · Total: \(totalFormatted)\n\nPuedes ver tus compras en la pestaña Perfil.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }

    func showError(message: String) {
        let alert = UIAlertController(
            title: "Error al procesar compra",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDelegate

extension CartViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let game = dataSource.itemIdentifier(for: indexPath) else { return }
        presenter.didSelectGame(game)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard let game = dataSource.itemIdentifier(for: indexPath) else { return nil }
        let remove = UIContextualAction(style: .destructive, title: "Quitar") { [weak self] _, _, completion in
            self?.presenter.didTapRemove(game)
            completion(true)
        }
        remove.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [remove])
    }
}
