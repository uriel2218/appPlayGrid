//
//  ProfilePresenter.swift
//  PlayGrid
//

import Foundation

struct ProfileViewModel {
    let initials: String
    let fullName: String
    let userNameText: String
    let email: String
    let phone: String
    let bornDate: String
    let genreText: String
    let orders: [Order]
    let isProfileIncomplete: Bool
}

protocol ProfileView: AnyObject {
    func display(_ viewModel: ProfileViewModel)
    func setLoading(_ isLoading: Bool)
    func showError(message: String)
}

protocol ProfilePresenter: AnyObject {
    var view: ProfileView? { get set }
    func viewWillAppear()
    func didPullToRefresh()
    func didTapEditProfile()
    func didConfirmLogout()
}

final class ProfilePresenterImplementation: ProfilePresenter {
    weak var view: ProfileView?

    private let authRepository: FirebaseAuthRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let orderRepository: OrderRepositoryProtocol
    private let cart: CartStoreProtocol
    private let onEditProfile: (UserProfile) -> Void
    private let onLogout: () -> Void

    private var currentProfile: UserProfile?
    private var orders: [Order] = []
    private var isLoading = false

    init(authRepository: FirebaseAuthRepositoryProtocol,
         userRepository: UserRepositoryProtocol,
         orderRepository: OrderRepositoryProtocol,
         cart: CartStoreProtocol,
         onEditProfile: @escaping (UserProfile) -> Void,
         onLogout: @escaping () -> Void) {
        self.authRepository = authRepository
        self.userRepository = userRepository
        self.orderRepository = orderRepository
        self.cart = cart
        self.onEditProfile = onEditProfile
        self.onLogout = onLogout
    }

    func viewWillAppear() {
        loadData(showBlockingLoader: currentProfile == nil)
    }

    func didPullToRefresh() {
        loadData(showBlockingLoader: false)
    }

    func didTapEditProfile() {
        let profile = currentProfile ?? makeFallbackProfile()
        onEditProfile(profile)
    }

    func didConfirmLogout() {
        do {
            try authRepository.signOut()
            cart.removeAll()
            onLogout()
        } catch {
            view?.showError(message: error.localizedDescription)
        }
    }

    private func loadData(showBlockingLoader: Bool) {
        guard !isLoading else { return }
        isLoading = true
        if showBlockingLoader {
            view?.setLoading(true)
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer {
                self.isLoading = false
                self.view?.setLoading(false)
            }

            let uid = self.authRepository.currentUser?.uid ?? ""
            var loadError: String?

            do {
                self.currentProfile = try await self.userRepository.fetch(userId: uid)
            } catch UserRepositoryError.userNotFound {
                self.currentProfile = self.makeFallbackProfile()
            } catch {
                self.currentProfile = self.currentProfile ?? self.makeFallbackProfile()
                loadError = error.localizedDescription
            }

            do {
                self.orders = try await self.orderRepository.fetchOrders()
            } catch {
                if loadError == nil {
                    loadError = error.localizedDescription
                }
            }

            self.render()
            if let loadError {
                self.view?.showError(message: loadError)
            }
        }
    }

    private func makeFallbackProfile() -> UserProfile {
        let user = authRepository.currentUser
        return UserProfile(
            id: user?.uid ?? "",
            name: "",
            email: user?.email ?? "",
            lastName: "",
            userName: "",
            phone: "",
            bornDate: "",
            genre: .male
        )
    }

    private func render() {
        let profile = currentProfile ?? makeFallbackProfile()
        let fullName = [profile.name, profile.lastName]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        let initialsSource = fullName.isEmpty ? profile.email : fullName
        let initials = initialsSource
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()

        let isIncomplete = profile.name.isEmpty || profile.lastName.isEmpty || profile.userName.isEmpty

        view?.display(ProfileViewModel(
            initials: initials.isEmpty ? "PG" : initials,
            fullName: fullName.isEmpty ? "Completa tu perfil" : fullName,
            userNameText: profile.userName.isEmpty ? "Sin nombre de usuario" : "@\(profile.userName)",
            email: profile.email.isEmpty ? "Sin correo" : profile.email,
            phone: profile.phone.isEmpty ? "No registrado" : profile.phone,
            bornDate: profile.bornDate.isEmpty ? "No registrada" : profile.bornDate,
            genreText: profile.genre == .female ? "Femenino" : "Masculino",
            orders: orders,
            isProfileIncomplete: isIncomplete
        ))
    }
}
