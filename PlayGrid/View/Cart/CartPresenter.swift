//
//  CartPresenter.swift
//  PlayGrid
//

import Foundation

struct CartViewModel {
    let games: [Game]
    let itemsCountText: String
    let subtotalText: String
    let savingsText: String?
    let totalText: String
    let isEmpty: Bool
}

protocol CartView: AnyObject {
    func display(_ viewModel: CartViewModel)
    func setLoading(_ isLoading: Bool)
    func showOrderConfirmation(order: Order)
    func showError(message: String)
}

protocol CartPresenter: AnyObject {
    var view: CartView? { get set }
    func viewDidLoad()
    func didTapRemove(_ game: Game)
    func didSelectGame(_ game: Game)
    func didTapCheckout()
    func didTapExplore()
}

final class CartPresenterImplementation: CartPresenter {
    weak var view: CartView?

    private let cart: CartStoreProtocol
    private let orderRepository: OrderRepositoryProtocol
    private let onSelectGame: (Game) -> Void
    private let onExplore: () -> Void
    private let onOrderCompleted: ((Order) -> Void)?
    private var isProcessingCheckout = false

    init(cart: CartStoreProtocol,
         orderRepository: OrderRepositoryProtocol = OrderRepository(),
         onSelectGame: @escaping (Game) -> Void,
         onExplore: @escaping () -> Void,
         onOrderCompleted: ((Order) -> Void)? = nil) {
        self.cart = cart
        self.orderRepository = orderRepository
        self.onSelectGame = onSelectGame
        self.onExplore = onExplore
        self.onOrderCompleted = onOrderCompleted
    }

    func viewDidLoad() {
        cart.observe(self) { [weak self] in
            self?.updateView()
        }
        updateView()
    }

    func didTapRemove(_ game: Game) {
        cart.remove(game)
    }

    func didSelectGame(_ game: Game) {
        onSelectGame(game)
    }

    func didTapCheckout() {
        guard !isProcessingCheckout, !cart.games.isEmpty else { return }
        isProcessingCheckout = true
        let gameIds = cart.games.map(\.id)
        view?.setLoading(true)

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer {
                self.isProcessingCheckout = false
                self.view?.setLoading(false)
            }
            do {
                let order = try await self.orderRepository.createOrder(gameIds: gameIds)
                self.cart.removeAll()
                self.view?.showOrderConfirmation(order: order)
                self.onOrderCompleted?(order)
            } catch {
                self.view?.showError(message: error.localizedDescription)
            }
        }
    }

    func didTapExplore() {
        onExplore()
    }

    private func updateView() {
        let count = cart.count
        view?.display(CartViewModel(
            games: cart.games,
            itemsCountText: count == 1 ? "1 juego" : "\(count) juegos",
            subtotalText: Game.format(cart.subtotal),
            savingsText: cart.savings > 0 ? "-\(Game.format(cart.savings))" : nil,
            totalText: Game.format(cart.total),
            isEmpty: count == 0
        ))
    }
}
