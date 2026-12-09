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
}

protocol HomePresenter: AnyObject {
    var view: HomeView? { get set }
    func viewDidLoad()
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
        repository.fetchGames { [weak self] games in
            DispatchQueue.main.async {
                self?.allGames = games
                self?.updateView()
            }
        }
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

        view?.display(HomeViewModel(
            categories: categories,
            featured: isFiltering ? [] : allGames.filter { $0.isFeatured },
            games: games,
            gamesSectionTitle: title,
            emptyMessage: games.isEmpty ? "No encontramos juegos.\nIntenta con otra búsqueda." : nil,
            cartCount: cart.count
        ))
    }
}
