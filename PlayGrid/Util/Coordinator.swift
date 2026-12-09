import UIKit

final class AppCoordinator {
    private let navigationController: UINavigationController
    private let factory: ViewControllerFactory
    
    init(navigationController: UINavigationController, factory: ViewControllerFactory) {
        self.navigationController = navigationController
        self.factory = factory
    }
    
    func start() {
        let viewController = factory.makeWelcomeViewController(
            onShowLogin: { [weak self] in
                self?.showLogin()
            },
            onShowSignUp: { [weak self] in
                self?.showSignUp()
            }
        )
        navigationController.viewControllers = [viewController]
    }
    
    private func showLogin() {
        let viewController = factory.makeLoginViewController(
            onLoginSuccess: { [weak self] in
                self?.showHome()
            },
            onRestorePassword: { [weak self] in
                self?.showRestorePassword()
            },
            onShowSignUp: { [weak self] in
                self?.showSignUp()
            }
        )
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showRestorePassword() {
        let viewController = factory.makeRestorePasswordViewController()
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showHome() {
        let viewController = factory.makeHomeViewController(
            onSelectGame: { [weak self] game in
                self?.showGameDetail(game)
            },
            onShowCart: { [weak self] in
                self?.showCart()
            }
        )
        // Reemplaza la pila para que no se pueda regresar al login.
        navigationController.setViewControllers([viewController], animated: true)
    }

    private func showGameDetail(_ game: Game) {
        let viewController = factory.makeGameDetailViewController(game: game) { [weak self] in
            self?.showCart()
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showCart() {
        // Si el carrito ya está abierto en la pila, regresa a él en lugar de abrir otro.
        if let cart = navigationController.viewControllers.first(where: { $0 is CartViewController }) {
            navigationController.popToViewController(cart, animated: true)
            return
        }
        let viewController = factory.makeCartViewController(
            onSelectGame: { [weak self] game in
                self?.showGameDetail(game)
            },
            onExplore: { [weak self] in
                self?.navigationController.popToRootViewController(animated: true)
            }
        )
        navigationController.pushViewController(viewController, animated: true)
    }
    
    private func showSignUp() {
        let viewController = factory.makeSignUpViewController(
            onSignUpSuccess: { [weak self] user in
                self?.showPersonalInfo(for: user)
            },
            onRequestLogin: { [weak self] in
                self?.showLogin()
            }
        )
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showPersonalInfo(for user: User) {
        let viewController = factory.makePersonalInfoViewController(user: user) { [weak self] in
            self?.showHome()
        }
        navigationController.pushViewController(viewController, animated: true)
    }
}

protocol ViewControllerFactory {
    func makeWelcomeViewController(onShowLogin: @escaping () -> Void, onShowSignUp: @escaping () -> Void) -> UIViewController
    func makeLoginViewController(onLoginSuccess: @escaping () -> Void,
                                 onRestorePassword: @escaping () -> Void,
                                 onShowSignUp: @escaping () -> Void) -> UIViewController
    func makeRestorePasswordViewController() -> UIViewController
    func makeSignUpViewController(onSignUpSuccess: @escaping (User) -> Void,
                                  onRequestLogin: @escaping () -> Void) -> UIViewController
    func makePersonalInfoViewController(user: User, onCompleted: @escaping () -> Void) -> UIViewController
    func makeHomeViewController(onSelectGame: @escaping (Game) -> Void,
                                onShowCart: @escaping () -> Void) -> UIViewController
    func makeGameDetailViewController(game: Game, onShowCart: @escaping () -> Void) -> UIViewController
    func makeCartViewController(onSelectGame: @escaping (Game) -> Void,
                                onExplore: @escaping () -> Void) -> UIViewController
}

final class AppDIContainer: ViewControllerFactory {
    private let authRepository: FirebaseAuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let gameRepository: GameRepository = MockGameRepository()
    /// Una sola instancia para que todas las pantallas vean el mismo carrito.
    private let cartStore: CartStoreProtocol = CartStore()
    
    init(authRepository: FirebaseAuthRepositoryProtocol = FirebaseAuthRepository(),
         userRepository: UserRepositoryProtocol = UserRepository()) {
        self.authRepository = authRepository
        self.userRepository = userRepository
    }
    
    func makeWelcomeViewController(onShowLogin: @escaping () -> Void, onShowSignUp: @escaping () -> Void) -> UIViewController {
        let presenter = WelcomePresenterImplementation(onShowLogin: onShowLogin, onShowSignUp: onShowSignUp)
        return WelcomeViewController(presenter: presenter)
    }
    
    func makeLoginViewController(onLoginSuccess: @escaping () -> Void,
                                 onRestorePassword: @escaping () -> Void,
                                 onShowSignUp: @escaping () -> Void) -> UIViewController {
        let validator = LoginValidator()
        let presenter = LoginPresenter(
            authRepository: authRepository,
            validator: validator,
            onLoginSuccess: onLoginSuccess,
            onRestorePassword: onRestorePassword,
            onShowSignUp: onShowSignUp
        )
        return LoginViewController(presenter: presenter)
    }

    func makeRestorePasswordViewController() -> UIViewController {
        return RestorePasswordViewController(nibName: "RestorePasswordViewController", bundle: nil)
    }
    
    func makeSignUpViewController(onSignUpSuccess: @escaping (User) -> Void,
                                  onRequestLogin: @escaping () -> Void) -> UIViewController {
        let validator = LoginValidator()
        let presenter = SignUpPresenter(
            authRepository: authRepository,
            validator: validator,
            onSignUpSuccess: onSignUpSuccess,
            onRequestLogin: onRequestLogin
        )
        return SignUpViewController(presenter: presenter)
    }

    func makePersonalInfoViewController(user: User, onCompleted: @escaping () -> Void) -> UIViewController {
        let presenter = PersonalInfoPresenter(
            user: user,
            userRepository: userRepository,
            onCompleted: onCompleted
        )
        return PersonalInfoViewController(presenter: presenter)
    }

    func makeHomeViewController(onSelectGame: @escaping (Game) -> Void,
                                onShowCart: @escaping () -> Void) -> UIViewController {
        let presenter = HomePresenterImplementation(repository: gameRepository,
                                                    cart: cartStore,
                                                    onSelectGame: onSelectGame,
                                                    onShowCart: onShowCart)
        return HomeViewController(presenter: presenter)
    }

    func makeGameDetailViewController(game: Game, onShowCart: @escaping () -> Void) -> UIViewController {
        let presenter = GameDetailPresenterImplementation(game: game, cart: cartStore, onShowCart: onShowCart)
        return GameDetailViewController(presenter: presenter)
    }

    func makeCartViewController(onSelectGame: @escaping (Game) -> Void,
                                onExplore: @escaping () -> Void) -> UIViewController {
        let presenter = CartPresenterImplementation(cart: cartStore,
                                                    onSelectGame: onSelectGame,
                                                    onExplore: onExplore)
        return CartViewController(presenter: presenter)
    }
}
