//
//  GameDetailPresenter.swift
//  PlayGrid
//

import Foundation

struct GameDetailViewModel {
    let game: Game
    let isInCart: Bool
    let cartButtonTitle: String
    let cartCount: Int
}

protocol GameDetailView: AnyObject {
    func display(_ viewModel: GameDetailViewModel)
    func showAddedToCartFeedback()
}

protocol GameDetailPresenter: AnyObject {
    var view: GameDetailView? { get set }
    func viewDidLoad()
    func didTapCartAction()
    func didTapCart()
}

final class GameDetailPresenterImplementation: GameDetailPresenter {
    weak var view: GameDetailView?

    private let game: Game
    private let cart: CartStoreProtocol
    private let onShowCart: () -> Void

    init(game: Game, cart: CartStoreProtocol, onShowCart: @escaping () -> Void) {
        self.game = game
        self.cart = cart
        self.onShowCart = onShowCart
    }

    func viewDidLoad() {
        // Si el juego se quita desde la pantalla del carrito, el botón se actualiza al regresar.
        cart.observe(self) { [weak self] in
            self?.updateView()
        }
        updateView()
    }

    func didTapCartAction() {
        if cart.contains(game) {
            cart.remove(game)
        } else {
            cart.add(game)
            view?.showAddedToCartFeedback()
        }
    }

    func didTapCart() {
        onShowCart()
    }

    private func updateView() {
        let isInCart = cart.contains(game)
        view?.display(GameDetailViewModel(
            game: game,
            isInCart: isInCart,
            cartButtonTitle: isInCart ? "Quitar del carrito" : "Agregar al carrito · \(game.formattedPrice)",
            cartCount: cart.count
        ))
    }
}
