import UIKit

final class AppCoordinator {
    private weak var window: UIWindow?
    private var navigationController: UINavigationController
    private let factory: ViewControllerFactory
    private let authRepository: FirebaseAuthRepositoryProtocol
    private var mainTabCoordinator: MainTabCoordinator?

    init(window: UIWindow? = nil,
         navigationController: UINavigationController,
         factory: ViewControllerFactory,
         authRepository: FirebaseAuthRepositoryProtocol = FirebaseAuthRepository()) {
        self.window = window
        self.navigationController = navigationController
        self.factory = factory
        self.authRepository = authRepository
    }

    func start() {
        if authRepository.currentUser != nil {
            showMainTabs(animated: false)
        } else {
            showWelcome(animated: false)
        }
    }

    private func showWelcome(animated: Bool) {
        let nav = UINavigationController()
        self.navigationController = nav
        let viewController = factory.makeWelcomeViewController(
            onShowLogin: { [weak self] in
                self?.showLogin()
            },
            onShowSignUp: { [weak self] in
                self?.showSignUp()
            }
        )
        nav.viewControllers = [viewController]
        setRootViewController(nav, animated: animated)
    }

    private func showLogin() {
        let viewController = factory.makeLoginViewController(
            onLoginSuccess: { [weak self] in
                self?.showMainTabs(animated: true)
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
            self?.showMainTabs(animated: true)
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func showMainTabs(animated: Bool) {
        let tabCoordinator = MainTabCoordinator(
            factory: factory,
            cartStore: factory.cartStore,
            onLogout: { [weak self] in
                self?.logout()
            }
        )
        self.mainTabCoordinator = tabCoordinator
        let tabBarController = tabCoordinator.start()
        setRootViewController(tabBarController, animated: animated)
    }

    private func logout() {
        mainTabCoordinator = nil
        showWelcome(animated: true)
    }

    private func setRootViewController(_ viewController: UIViewController, animated: Bool) {
        guard let window else {
            navigationController.setViewControllers([viewController], animated: animated)
            return
        }
        if animated {
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
                window.rootViewController = viewController
            }
        } else {
            window.rootViewController = viewController
        }
        window.makeKeyAndVisible()
    }
}

protocol ViewControllerFactory {
    var cartStore: CartStoreProtocol { get }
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
                                onExplore: @escaping () -> Void,
                                onOrderCompleted: ((Order) -> Void)?) -> UIViewController
    func makeProfileViewController(onEditProfile: @escaping (UserProfile) -> Void,
                                   onLogout: @escaping () -> Void) -> UIViewController
    func makeEditProfileViewController(profile: UserProfile,
                                       onSaved: @escaping (UserProfile) -> Void) -> UIViewController
}

final class AppDIContainer: ViewControllerFactory {
    private let apiClient: APIClientProtocol
    private let authRepository: FirebaseAuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let gameRepository: GameRepository
    private let orderRepository: OrderRepositoryProtocol
    /// Una sola instancia para que todas las pantallas vean el mismo carrito.
    let cartStore: CartStoreProtocol = CartStore()

    init(apiClient: APIClientProtocol = APIClient(),
         authRepository: FirebaseAuthRepositoryProtocol = FirebaseAuthRepository()) {
        self.apiClient = apiClient
        self.authRepository = authRepository
        self.userRepository = UserRepository(apiClient: apiClient)
        self.gameRepository = RemoteGameRepository(apiClient: apiClient)
        self.orderRepository = OrderRepository(apiClient: apiClient)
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
        let presenter = HomePresenterImplementation(
            repository: gameRepository,
            cart: cartStore,
            onSelectGame: onSelectGame,
            onShowCart: onShowCart
        )
        return HomeViewController(presenter: presenter)
    }

    func makeGameDetailViewController(game: Game, onShowCart: @escaping () -> Void) -> UIViewController {
        let presenter = GameDetailPresenterImplementation(game: game, cart: cartStore, onShowCart: onShowCart)
        return GameDetailViewController(presenter: presenter)
    }

    func makeCartViewController(onSelectGame: @escaping (Game) -> Void,
                                onExplore: @escaping () -> Void,
                                onOrderCompleted: ((Order) -> Void)?) -> UIViewController {
        let presenter = CartPresenterImplementation(
            cart: cartStore,
            orderRepository: orderRepository,
            onSelectGame: onSelectGame,
            onExplore: onExplore,
            onOrderCompleted: onOrderCompleted
        )
        return CartViewController(presenter: presenter)
    }

    func makeProfileViewController(onEditProfile: @escaping (UserProfile) -> Void,
                                   onLogout: @escaping () -> Void) -> UIViewController {
        let presenter = ProfilePresenterImplementation(
            authRepository: authRepository,
            userRepository: userRepository,
            orderRepository: orderRepository,
            cart: cartStore,
            onEditProfile: onEditProfile,
            onLogout: onLogout
        )
        return ProfileViewController(presenter: presenter)
    }

    func makeEditProfileViewController(profile: UserProfile,
                                       onSaved: @escaping (UserProfile) -> Void) -> UIViewController {
        return EditProfileViewController(
            profile: profile,
            userRepository: userRepository,
            onSaved: onSaved
        )
    }
}
