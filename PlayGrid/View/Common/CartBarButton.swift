//
//  CartBarButton.swift
//  PlayGrid
//

import UIKit

extension UIBarButtonItem {
    /// Botón de carrito para la barra de navegación.
    static func cartButton(action: @escaping () -> Void) -> UIBarButtonItem {
        let button = UIBarButtonItem(
            image: UIImage(systemName: "cart"),
            primaryAction: UIAction { _ in action() }
        )
        button.tintColor = .pgNavy
        button.accessibilityLabel = "Carrito"
        return button
    }

    /// Muestra el número de juegos en el carrito (globo rojo de iOS 26).
    func setCartCount(_ count: Int) {
        badge = count > 0 ? .count(count) : nil
        image = UIImage(systemName: count > 0 ? "cart.fill" : "cart")
        accessibilityValue = count > 0 ? "\(count) juegos" : "vacío"
    }
}
