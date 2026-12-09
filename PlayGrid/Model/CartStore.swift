//
//  CartStore.swift
//  PlayGrid
//

import Foundation

/// Carrito compartido por todas las pantallas.
/// Hay una sola instancia, creada en `AppDIContainer`.
protocol CartStoreProtocol: AnyObject {
    var games: [Game] { get }
    var count: Int { get }
    var subtotal: Double { get }
    var total: Double { get }
    var savings: Double { get }

    func contains(_ game: Game) -> Bool
    func add(_ game: Game)
    func remove(_ game: Game)
    func removeAll()

    /// Ejecuta `onChange` cada vez que cambia el carrito, mientras `owner` siga vivo.
    func observe(_ owner: AnyObject, onChange: @escaping () -> Void)
}

final class CartStore: CartStoreProtocol {
    private(set) var games: [Game] = []
    private var observers: [Observer] = []

    private struct Observer {
        weak var owner: AnyObject?
        let onChange: () -> Void
    }

    var count: Int { games.count }
    var subtotal: Double { games.reduce(0) { $0 + $1.price } }
    var total: Double { games.reduce(0) { $0 + $1.finalPrice } }
    var savings: Double { subtotal - total }

    func contains(_ game: Game) -> Bool {
        games.contains { $0.id == game.id }
    }

    func add(_ game: Game) {
        // Los juegos son digitales: cada uno se agrega una sola vez.
        guard !contains(game) else { return }
        games.append(game)
        notify()
    }

    func remove(_ game: Game) {
        games.removeAll { $0.id == game.id }
        notify()
    }

    func removeAll() {
        games.removeAll()
        notify()
    }

    func observe(_ owner: AnyObject, onChange: @escaping () -> Void) {
        observers.append(Observer(owner: owner, onChange: onChange))
    }

    private func notify() {
        observers.removeAll { $0.owner == nil }
        observers.forEach { $0.onChange() }
    }
}
