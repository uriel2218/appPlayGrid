import Foundation

protocol PersonalInfoView: AnyObject {
    func showLoading()
    func hideLoading()
    func showErrorAlert(message: String)
    func setSaveButtonEnabled(_ isEnabled: Bool)
}

protocol PersonalInfoPresenterProtocol: AnyObject {
    var view: PersonalInfoView? { get set }
    func validateForm(name: String, lastName: String, userName: String, phone: String, bornDate: String)
    func saveProfile(name: String, lastName: String, userName: String, phone: String, bornDate: String, genre: UserGenre)
}

final class PersonalInfoPresenter: PersonalInfoPresenterProtocol {
    weak var view: PersonalInfoView?
    private let user: User
    private let userRepository: UserRepositoryProtocol
    private let onCompleted: (() -> Void)?
    
    init(user: User, userRepository: UserRepositoryProtocol = UserRepository(), onCompleted: (() -> Void)? = nil) {
        self.user = user
        self.userRepository = userRepository
        self.onCompleted = onCompleted
    }
    
    func validateForm(name: String, lastName: String, userName: String, phone: String, bornDate: String) {
        let isValid = !name.trimmingCharacters(in: .whitespaces).isEmpty &&
                      !lastName.trimmingCharacters(in: .whitespaces).isEmpty &&
                      !userName.trimmingCharacters(in: .whitespaces).isEmpty &&
                      phone.count >= 10 &&
                      !bornDate.isEmpty
        view?.setSaveButtonEnabled(isValid)
    }
    
    @MainActor
    func saveProfile(name: String, lastName: String, userName: String, phone: String, bornDate: String, genre: UserGenre) {
        let profile = UserProfile(
            id: user.uid,
            name: name,
            email: user.email ?? "",
            lastName: lastName,
            userName: userName,
            phone: phone,
            bornDate: bornDate,
            genre: genre
        )
        
        view?.showLoading()
        Task {
            do {
                try await userRepository.save(profile)
                view?.hideLoading()
                onCompleted?()
            } catch {
                view?.hideLoading()
                let message = (error as? UserRepositoryError)?.errorDescription ?? error.localizedDescription
                view?.showErrorAlert(message: message)
            }
        }
    }
}
