//
//  HomePresenter.swift
//  PlayGrid
//

import Foundation

nonisolated struct CategoryItem: Hashable, Sendable {
    let category: GameCategory
    let isSelected: Bool
}

struct HomeViewModel {
    let categories: [CategoryItem]
    let featured: [Game]
    let games: [Game]
    let gamesSectionTitle: String
    let emptyMessage: String?
    let cartCount: Int
}

protocol HomeView: AnyObject {
    func display(_ viewModel: HomeViewModel)
    func setLoading(_ isLoading: Bool)
    func showError(message: String)
}

protocol HomePresenter: AnyObject {
    var view: HomeView? { get set }
    func viewDidLoad()
    func didPullToRefresh()
    func didSelectCategory(_ category: GameCategory)
    func didSearch(_ text: String)
    func didSelectGame(_ game: Game)
    func didTapCart()
}

final class HomePresenterImplementation: HomePresenter {
    weak var view: HomeView?

    private let repository: GameRepository
    private let cart: CartStoreProtocol
    private let onSelectGame: (Game) -> Void
    private let onShowCart: () -> Void

    private var allGames: [Game] = []
    private var selectedCategory: GameCategory = .all
    private var searchText = ""
    private var isFetching = false

    init(repository: GameRepository,
         cart: CartStoreProtocol,
         onSelectGame: @escaping (Game) -> Void,
         onShowCart: @escaping () -> Void) {
        self.repository = repository
        self.cart = cart
        self.onSelectGame = onSelectGame
        self.onShowCart = onShowCart
    }

    func viewDidLoad() {
        cart.observe(self) { [weak self] in
            self?.updateView()
        }
        loadGames(showBlockingLoader: true)
    }

    func didPullToRefresh() {
        loadGames(showBlockingLoader: false)
    }

    func didSelectCategory(_ category: GameCategory) {
        guard category != selectedCategory else { return }
        selectedCategory = category
        updateView()
    }

    func didSearch(_ text: String) {
        searchText = text.trimmingCharacters(in: .whitespaces)
        updateView()
    }

    func didSelectGame(_ game: Game) {
        onSelectGame(game)
    }

    func didTapCart() {
        onShowCart()
    }

    private func loadGames(showBlockingLoader: Bool) {
        guard !isFetching else { return }
        isFetching = true
        if showBlockingLoader {
            view?.setLoading(true)
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer {
                self.isFetching = false
                self.view?.setLoading(false)
            }
            do {
                self.allGames = try await self.repository.fetchGames()
                self.updateView()
            } catch {
                self.updateView()
                self.view?.showError(message: error.localizedDescription)
            }
        }
    }

    private func updateView() {
        let categories = ([GameCategory.all] + Genre.allCases.map { GameCategory.genre($0) })
            .map { CategoryItem(category: $0, isSelected: $0 == selectedCategory) }

        let isFiltering = selectedCategory != .all || !searchText.isEmpty

        let games = allGames.filter { game in
            let matchesCategory: Bool
            switch selectedCategory {
            case .all: matchesCategory = true
            case .genre(let genre): matchesCategory = game.genre == genre
            }
            let matchesSearch = searchText.isEmpty
                || game.title.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }

        let title: String
        if !searchText.isEmpty {
            title = "Resultados"
        } else if case .genre(let genre) = selectedCategory {
            title = genre.rawValue
        } else {
            title = "Populares"
        }

        let emptyText: String?
        if games.isEmpty {
            emptyText = allGames.isEmpty
                ? "No se pudieron cargar los videojuegos.\nDesliza hacia abajo para reintentar."
                : "No encontramos juegos.\nIntenta con otra búsqueda."
        } else {
            emptyText = nil
        }

        view?.display(HomeViewModel(
            categories: categories,
            featured: isFiltering ? [] : allGames.filter { $0.isFeatured },
            games: games,
            gamesSectionTitle: title,
            emptyMessage: emptyText,
            cartCount: cart.count
        ))
    }
}
