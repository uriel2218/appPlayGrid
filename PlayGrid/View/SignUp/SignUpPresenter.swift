import Foundation

protocol SignUpView: AnyObject {
    func showEmailError(message: String?)
    func showPasswordError(message: String?)
    func setSignUpButtonEnabled(_ isEnabled: Bool)
    func showLoading()
    func hideLoading()
    func showErrorAlert(message: String)
}

protocol SignUpPresenterProtocol: AnyObject {
    var view: SignUpView? { get set }
    func emailDidEndEditing(_ email: String)
    func passwordDidEndEditing(_ password: String)
    func fieldsDidChange(email: String, password: String)
    func signUp(email: String, password: String)
    func requestLogin()
}

final class SignUpPresenter: SignUpPresenterProtocol {
    weak var view: SignUpView?
    private let authRepository: FirebaseAuthRepositoryProtocol
    private let validator: LoginValidatorProtocol
    private let onSignUpSuccess: ((User) -> Void)?
    private let onRequestLogin: (() -> Void)?
    
    init(authRepository: FirebaseAuthRepositoryProtocol = FirebaseAuthRepository(),
         validator: LoginValidatorProtocol = LoginValidator(),
         onSignUpSuccess: ((User) -> Void)? = nil,
         onRequestLogin: (() -> Void)? = nil) {
        self.authRepository = authRepository
        self.validator = validator
        self.onSignUpSuccess = onSignUpSuccess
        self.onRequestLogin = onRequestLogin
    }
    
    convenience init(onSignUpSuccess: @escaping () -> Void) {
        self.init(onSignUpSuccess: { _ in onSignUpSuccess() })
    }
    
    func emailDidEndEditing(_ email: String) {
        let error = validator.validateEmail(email)
        view?.showEmailError(message: error?.message)
    }
    
    func passwordDidEndEditing(_ password: String) {
        let error = validator.validatePassword(password)
        view?.showPasswordError(message: error?.message)
    }
    
    func fieldsDidChange(email: String, password: String) {
        let isEmailValid = validator.validateEmail(email) == nil
        let isPasswordValid = validator.validatePassword(password) == nil
        view?.setSignUpButtonEnabled(isEmailValid && isPasswordValid)
    }
    
    @MainActor
    func signUp(email: String, password: String) {
        guard validator.validateEmail(email) == nil,
              validator.validatePassword(password) == nil else {
            return
        }
        
        view?.showLoading()
        Task {
            do {
                let user = try await authRepository.signUp(email: email, password: password)
                view?.hideLoading()
                onSignUpSuccess?(user)
            } catch {
                view?.hideLoading()
                let errorMessage = (error as? AuthError)?.errorDescription ?? error.localizedDescription
                view?.showErrorAlert(message: errorMessage)
            }
        }
    }
    
    func requestLogin() {
        onRequestLogin?()
    }
}
