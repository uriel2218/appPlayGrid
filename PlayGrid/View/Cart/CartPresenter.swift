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
    func showCheckoutUnavailable(total: String)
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
    private let onSelectGame: (Game) -> Void
    private let onExplore: () -> Void

    init(cart: CartStoreProtocol,
         onSelectGame: @escaping (Game) -> Void,
         onExplore: @escaping () -> Void) {
        self.cart = cart
        self.onSelectGame = onSelectGame
        self.onExplore = onExplore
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
        // TODO: conectar con el endpoint de compras / transacciones.
        view?.showCheckoutUnavailable(total: Game.format(cart.total))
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
