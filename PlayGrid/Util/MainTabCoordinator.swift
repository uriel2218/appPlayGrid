//
//  MainTabCoordinator.swift
//  PlayGrid
//

import UIKit

final class MainTabCoordinator {
    let tabBarController: UITabBarController
    private let factory: ViewControllerFactory
    private let cartStore: CartStoreProtocol
    private let onLogout: () -> Void

    private let homeNav = UINavigationController()
    private let cartNav = UINavigationController()
    private let profileNav = UINavigationController()

    init(factory: ViewControllerFactory,
         cartStore: CartStoreProtocol,
         onLogout: @escaping () -> Void) {
        self.factory = factory
        self.cartStore = cartStore
        self.onLogout = onLogout
        self.tabBarController = UITabBarController()
    }

    func start() -> UITabBarController {
        configureHomeTab()
        configureCartTab()
        configureProfileTab()

        tabBarController.viewControllers = [homeNav, cartNav, profileNav]
        tabBarController.tabBar.tintColor = .pgPrimary

        cartStore.observe(self) { [weak self] in
            self?.updateCartBadge()
        }
        updateCartBadge()

        return tabBarController
    }

    private func configureHomeTab() {
        let homeVC = factory.makeHomeViewController(
            onSelectGame: { [weak self] game in
                self?.showGameDetail(game, in: self?.homeNav)
            },
            onShowCart: { [weak self] in
                self?.tabBarController.selectedIndex = 1
            }
        )
        homeNav.viewControllers = [homeVC]
        homeNav.tabBarItem = UITabBarItem(
            title: "Inicio",
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )
    }

    private func configureCartTab() {
        let cartVC = factory.makeCartViewController(
            onSelectGame: { [weak self] game in
                self?.showGameDetail(game, in: self?.cartNav)
            },
            onExplore: { [weak self] in
                self?.tabBarController.selectedIndex = 0
                self?.homeNav.popToRootViewController(animated: true)
            },
            onOrderCompleted: { _ in }
        )
        cartNav.viewControllers = [cartVC]
        cartNav.tabBarItem = UITabBarItem(
            title: "Carrito",
            image: UIImage(systemName: "cart"),
            selectedImage: UIImage(systemName: "cart.fill")
        )
    }

    private func configureProfileTab() {
        let profileVC = factory.makeProfileViewController(
            onEditProfile: { [weak self] profile in
                self?.showEditProfile(profile)
            },
            onLogout: { [weak self] in
                self?.onLogout()
            }
        )
        profileNav.viewControllers = [profileVC]
        profileNav.tabBarItem = UITabBarItem(
            title: "Perfil",
            image: UIImage(systemName: "person.circle"),
            selectedImage: UIImage(systemName: "person.circle.fill")
        )
    }

    private func showGameDetail(_ game: Game, in nav: UINavigationController?) {
        let detailVC = factory.makeGameDetailViewController(game: game) { [weak self] in
            self?.tabBarController.selectedIndex = 1
        }
        nav?.pushViewController(detailVC, animated: true)
    }

    private func showEditProfile(_ profile: UserProfile) {
        let editVC = factory.makeEditProfileViewController(profile: profile) { [weak self] _ in
            self?.profileNav.popViewController(animated: true)
        }
        profileNav.pushViewController(editVC, animated: true)
    }

    private func updateCartBadge() {
        let count = cartStore.count
        cartNav.tabBarItem.badgeValue = count > 0 ? "\(count)" : nil
    }
}
