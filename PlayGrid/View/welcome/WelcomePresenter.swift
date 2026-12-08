import Foundation

protocol WelcomePresenter: AnyObject {
    func showLogin()
}

final class WelcomePresenterImplementation: WelcomePresenter {
    private let onShowLogin: () -> Void
    
    init(onShowLogin: @escaping () -> Void) {
        self.onShowLogin = onShowLogin
    }
    
    func showLogin() {
        onShowLogin()
    }
}
