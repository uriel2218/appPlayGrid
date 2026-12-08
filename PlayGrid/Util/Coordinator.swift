import UIKit

final class AppCoordinator {
    private let navigationController: UINavigationController
    private let factory: ViewControllerFactory
    
    init(navigationController: UINavigationController, factory: ViewControllerFactory) {
        self.navigationController = navigationController
        self.factory = factory
    }
    
    func start() {
        let viewController = factory.makeWelcomeViewController { [weak self] in
            self?.showLogin()
        }
        navigationController.viewControllers = [viewController]
    }
    
    private func showLogin() {
        let viewController = factory.makeLoginViewController { [weak self] in
            print("Login success - usuario autenticado correctamente")
        }
        navigationController.pushViewController(viewController, animated: true)
    }
}

protocol ViewControllerFactory {
    func makeWelcomeViewController(onShowLogin: @escaping () -> Void) -> UIViewController
    func makeLoginViewController(onLoginSuccess: @escaping () -> Void) -> UIViewController
}

final class AppDIContainer: ViewControllerFactory {
    private let authRepository: FirebaseAuthRepositoryProtocol
    
    init(authRepository: FirebaseAuthRepositoryProtocol = FirebaseAuthRepository()) {
        self.authRepository = authRepository
    }
    
    func makeWelcomeViewController(onShowLogin: @escaping () -> Void) -> UIViewController {
        let presenter = WelcomePresenterImplementation(onShowLogin: onShowLogin)
        return WelcomeViewController(presenter: presenter)
    }
    
    func makeLoginViewController(onLoginSuccess: @escaping () -> Void) -> UIViewController {
        let validator = LoginValidator()
        let presenter = LoginPresenter(authRepository: authRepository, validator: validator, onLoginSuccess: onLoginSuccess)
        return LoginViewController(presenter: presenter)
    }
}
