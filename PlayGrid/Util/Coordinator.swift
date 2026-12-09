//
//  Coordinator.swift
//  PlayGrid
//
//  Created by Macbook Air 5 on 08/10/26.
//

import UIKit

final class AppCoordinator { //ejecuta las vistas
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
        let viewController = factory.makeLoginViewController { [weak self] in
            // Handle success login navigation
            print("Login success")
        }
        navigationController.pushViewController(viewController, animated: true)
    }
    
    private func showSignUp() {
        let viewController = factory.makeSignUpViewController { [weak self] in
            print("SignUp success")
        }
        navigationController.pushViewController(viewController, animated: true)
    }
}

protocol ViewControllerFactory {
    func makeWelcomeViewController(onShowLogin: @escaping () -> Void, onShowSignUp: @escaping () -> Void) -> UIViewController
    func makeLoginViewController(onLoginSuccess: @escaping () -> Void) -> UIViewController
    func makeSignUpViewController(onSignUpSuccess: @escaping () -> Void) -> UIViewController
}

final class AppDIContainer: ViewControllerFactory {
    func makeWelcomeViewController(onShowLogin: @escaping () -> Void, onShowSignUp: @escaping () -> Void) -> UIViewController {
        let presenter = WelcomePresenterImplementation(onShowLogin: onShowLogin, onShowSignUp: onShowSignUp)
        return WelcomeViewController(presenter: presenter)
    }
    
    func makeLoginViewController(onLoginSuccess: @escaping () -> Void) -> UIViewController {
        let validator = LoginValidator()
        let presenter = LoginPresenter(onLoginSuccess: onLoginSuccess, validator: validator, authRepository: AuthRepository.shared)
            
        return LoginViewController(presenter: presenter)
    }
    
    func makeSignUpViewController(onSignUpSuccess: @escaping () -> Void) -> UIViewController {
        let presenter = SignUpPresenter(onSignUpSuccess: onSignUpSuccess)
        return SignUpViewController(presenter: presenter)
    }
}
