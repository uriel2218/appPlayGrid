import Foundation

protocol LoginView: AnyObject {
    func showEmailError(message: String?)
    func showPasswordError(message: String?)
    func setLoginButtonEnabled(_ isEnabled: Bool)
    func showLoading()
    func hideLoading()
    func manageLoader(_ isLoading: Bool)
    func showErrorAlert(message: String)
}

final class LoginPresenter {
    weak var view: LoginView?
    private let authRepository: FirebaseAuthRepositoryProtocol
    private let validator: LoginValidatorProtocol
    private let onLoginSuccess: () -> Void
    
    init(authRepository: FirebaseAuthRepositoryProtocol = FirebaseAuthRepository(),
         validator: LoginValidatorProtocol = LoginValidator(),
         onLoginSuccess: @escaping () -> Void) {
        self.authRepository = authRepository
        self.validator = validator
        self.onLoginSuccess = onLoginSuccess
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
        view?.setLoginButtonEnabled(isEmailValid && isPasswordValid)
    }
    
    @MainActor
    func login(email: String, password: String) {
        guard validator.validateEmail(email) == nil,
              validator.validatePassword(password) == nil else {
            return
        }
        
        view?.showLoading()
        view?.manageLoader(true)
        Task {
            do {
                _ = try await authRepository.signIn(email: email, password: password)
                view?.hideLoading()
                view?.manageLoader(false)
                onLoginSuccess()
            } catch {
                view?.hideLoading()
                view?.manageLoader(false)
                let errorMessage = (error as? AuthError)?.errorDescription ?? error.localizedDescription
                view?.showErrorAlert(message: errorMessage)
            }
        }
    }
}
