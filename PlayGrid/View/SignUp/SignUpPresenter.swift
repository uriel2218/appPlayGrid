//
//  SignUpPresenter.swift
//  PlayGrid
//

import Foundation

protocol SignUpPresenterProtocol: AnyObject {
}

final class SignUpPresenter: SignUpPresenterProtocol {
    private let onSignUpSuccess: () -> Void
    
    init(onSignUpSuccess: @escaping () -> Void) {
        self.onSignUpSuccess = onSignUpSuccess
    }
}
