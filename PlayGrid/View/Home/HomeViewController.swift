//
//  HomeViewController.swift
//  PlayGrid
//

import UIKit

final class HomeViewController: UIViewController {

    nonisolated private enum Section: Int, Hashable, Sendable {
        case categories, featured, games
    }

    nonisolated private enum Item: Hashable, Sendable {
        case category(CategoryItem)
        case featured(Game)
        case game(Game)
    }

    private let presenter: HomePresenter
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, Item>!
    private let searchController = UISearchController(searchResultsController: nil)
    private let emptyLabel = UILabel()
    private let refreshControl = UIRefreshControl()
    private var gamesSectionTitle = "Populares"
    private var cartBarButton: UIBarButtonItem!

    init(presenter: HomePresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .pgBackground
        setupNavigation()
        setupCollectionView()
        setupDataSource()

        presenter.view = self
        presenter.viewDidLoad()
    }

    // MARK: - Setup

    private func setupNavigation() {
        title = "Inicio"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        navigationItem.hidesBackButton = true

        let logoView = UIImageView(image: UIImage(named: "logo"))
        logoView.contentMode = .scaleAspectFit
        logoView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            logoView.widthAnchor.constraint(equalToConstant: 34),
            logoView.heightAnchor.constraint(equalToConstant: 34)
        ])
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: logoView)

        cartBarButton = UIBarButtonItem.cartButton { [weak self] in self?.presenter.didTapCart() }
        navigationItem.rightBarButtonItem = cartBarButton

        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Buscar juegos"
        searchController.searchBar.tintColor = .pgNavy
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupCollectionView() {
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        collectionView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        emptyLabel.font = .systemFont(ofSize: 16, weight: .medium)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
    }

    @objc private func handleRefresh() {
        presenter.didPullToRefresh()
    }

    private func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { [weak self] sectionIndex, _ in
            guard let self, let section = self.dataSource?.sectionIdentifier(for: sectionIndex) else {
                return nil
            }
            switch section {
            case .categories: return self.makeCategoriesSection()
            case .featured: return self.makeFeaturedSection()
            case .games: return self.makeGamesSection()
            }
        }
    }

    private func makeHeader() -> NSCollectionLayoutBoundarySupplementaryItem {
        NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .estimated(32)),
            elementKind: UICollectionView.elementKindSectionHeader,
            alignment: .top
        )
    }

    private func makeCategoriesSection() -> NSCollectionLayoutSection {
        let size = NSCollectionLayoutSize(widthDimension: .estimated(90), heightDimension: .absolute(36))
        let item = NSCollectionLayoutItem(layoutSize: size)
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous
        section.interGroupSpacing = 8
        section.contentInsets = .init(top: 8, leading: 16, bottom: 16, trailing: 16)
        return section
    }

    private func makeFeaturedSection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(1),
                                                            heightDimension: .fractionalHeight(1)))
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(widthDimension: .fractionalWidth(0.88), heightDimension: .absolute(200)),
            subitems: [item]
        )
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .groupPagingCentered
        section.interGroupSpacing = 12
        section.contentInsets = .init(top: 8, leading: 0, bottom: 24, trailing: 0)
        let header = makeHeader()
        header.contentInsets = .init(top: 0, leading: 16, bottom: 0, trailing: 16)
        section.boundarySupplementaryItems = [header]
        return section
    }

    private func makeGamesSection() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(0.5),
                                                            heightDimension: .fractionalHeight(1)))
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .absolute(250)),
            repeatingSubitem: item,
            count: 2
        )
        group.interItemSpacing = .fixed(12)
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = .init(top: 8, leading: 16, bottom: 24, trailing: 16)
        section.boundarySupplementaryItems = [makeHeader()]
        return section
    }

    private func setupDataSource() {
        let categoryCell = UICollectionView.CellRegistration<CategoryCell, CategoryItem> { cell, _, item in
            cell.configure(with: item)
        }
        let featuredCell = UICollectionView.CellRegistration<FeaturedGameCell, Game> { cell, _, game in
            cell.configure(with: game)
        }
        let gameCell = UICollectionView.CellRegistration<GameCardCell, Game> { cell, _, game in
            cell.configure(with: game)
        }

        dataSource = UICollectionViewDiffableDataSource<Section, Item>(collectionView: collectionView) { collectionView, indexPath, item in
            switch item {
            case .category(let category):
                return collectionView.dequeueConfiguredReusableCell(using: categoryCell, for: indexPath, item: category)
            case .featured(let game):
                return collectionView.dequeueConfiguredReusableCell(using: featuredCell, for: indexPath, item: game)
            case .game(let game):
                return collectionView.dequeueConfiguredReusableCell(using: gameCell, for: indexPath, item: game)
            }
        }

        let header = UICollectionView.SupplementaryRegistration<SectionHeaderView>(
            elementKind: UICollectionView.elementKindSectionHeader
        ) { [weak self] header, _, indexPath in
            guard let self, let section = self.dataSource.sectionIdentifier(for: indexPath.section) else { return }
            header.titleLabel.text = section == .featured ? "Destacados" : self.gamesSectionTitle
        }

        dataSource.supplementaryViewProvider = { collectionView, _, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: header, for: indexPath)
        }
    }
}

// MARK: - HomeView

extension HomeViewController: HomeView {
    func display(_ viewModel: HomeViewModel) {
        let titleChanged = gamesSectionTitle != viewModel.gamesSectionTitle
        gamesSectionTitle = viewModel.gamesSectionTitle

        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
        snapshot.appendSections([.categories])
        snapshot.appendItems(viewModel.categories.map { .category($0) }, toSection: .categories)

        if !viewModel.featured.isEmpty {
            snapshot.appendSections([.featured])
            snapshot.appendItems(viewModel.featured.map { .featured($0) }, toSection: .featured)
        }

        if !viewModel.games.isEmpty {
            snapshot.appendSections([.games])
            snapshot.appendItems(viewModel.games.map { .game($0) }, toSection: .games)
        }

        dataSource.apply(snapshot, animatingDifferences: true) { [weak self] in
            // El título de la sección no es un item, así que se refresca a mano.
            guard titleChanged, let self,
                  let index = self.dataSource.index(for: .games) else { return }
            let header = self.collectionView.supplementaryView(
                forElementKind: UICollectionView.elementKindSectionHeader,
                at: IndexPath(item: 0, section: index)
            ) as? SectionHeaderView
            header?.titleLabel.text = self.gamesSectionTitle
        }

        cartBarButton.setCartCount(viewModel.cartCount)

        emptyLabel.text = viewModel.emptyMessage
        collectionView.backgroundView = viewModel.emptyMessage == nil ? nil : emptyLabel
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
        let alert = UIAlertController(
            title: "Error al cargar catálogo",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Reintentar", style: .default) { [weak self] _ in
            self?.presenter.didPullToRefresh()
        })
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionViewDelegate

extension HomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        switch item {
        case .category(let category):
            presenter.didSelectCategory(category.category)
        case .featured(let game), .game(let game):
            presenter.didSelectGame(game)
        }
    }
}

// MARK: - UISearchResultsUpdating

extension HomeViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        presenter.didSearch(searchController.searchBar.text ?? "")
    }
}
