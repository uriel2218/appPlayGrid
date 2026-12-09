//
//  WelcomePresenter.swift
//  PlayGrid
//

import Foundation

protocol WelcomePresenter: AnyObject {
    func showLogin()
    func showSignUp()
}

final class WelcomePresenterImplementation: WelcomePresenter {
    private let onShowLogin: () -> Void
    private let onShowSignUp: () -> Void
    
    init(onShowLogin: @escaping () -> Void, onShowSignUp: @escaping () -> Void) {
        self.onShowLogin = onShowLogin
        self.onShowSignUp = onShowSignUp
    }
    
    func showLogin() {
        onShowLogin()
    }
    
    func showSignUp() {
        onShowSignUp()
    }
}
