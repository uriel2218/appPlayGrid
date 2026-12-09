//
//  EditProfileViewController.swift
//  PlayGrid
//

import UIKit

final class EditProfileViewController: UIViewController {
    private let profile: UserProfile
    private let userRepository: UserRepositoryProtocol
    private let onSaved: (UserProfile) -> Void

    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    private let nameField = UITextField()
    private let lastNameField = UITextField()
    private let userNameField = UITextField()
    private let phoneField = UITextField()
    private let bornDateField = DatePickerTextField()
    private let genreControl = UISegmentedControl(items: ["Masculino", "Femenino"])
    private let saveButton = UIButton(type: .system)

    init(profile: UserProfile,
         userRepository: UserRepositoryProtocol,
         onSaved: @escaping (UserProfile) -> Void) {
        self.profile = profile
        self.userRepository = userRepository
        self.onSaved = onSaved
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Editar información"
        view.backgroundColor = .pgBackground
        navigationItem.largeTitleDisplayMode = .never

        setupUI()
        prefillFields()
        validateForm()
    }

    private func setupUI() {
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20)
        ])

        configureField(nameField, placeholder: "Nombre")
        configureField(lastNameField, placeholder: "Apellido")
        configureField(userNameField, placeholder: "Nombre de usuario", autocapitalization: .none)
        configureField(phoneField, placeholder: "Teléfono (10 dígitos)", keyboardType: .phonePad)
        configureField(bornDateField, placeholder: "Fecha de nacimiento (dd/MM/yyyy)")
        bornDateField.onDateSelected = { [weak self] _ in
            self?.validateForm()
        }

        stack.addArrangedSubview(labeled("Nombre", field: nameField))
        stack.addArrangedSubview(labeled("Apellido", field: lastNameField))
        stack.addArrangedSubview(labeled("Nombre de usuario", field: userNameField))
        stack.addArrangedSubview(labeled("Teléfono", field: phoneField))
        stack.addArrangedSubview(labeled("Fecha de nacimiento", field: bornDateField))
        stack.addArrangedSubview(labeled("Género", field: genreControl))

        var config = UIButton.Configuration.filled()
        config.title = "Guardar cambios"
        config.baseBackgroundColor = .pgNavy
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        config.contentInsets = .init(top: 14, leading: 16, bottom: 14, trailing: 16)
        saveButton.configuration = config
        saveButton.addAction(UIAction { [weak self] _ in
            self?.saveTapped()
        }, for: .touchUpInside)

        stack.setCustomSpacing(24, after: stack.arrangedSubviews.last!)
        stack.addArrangedSubview(saveButton)
    }

    private func configureField(_ field: UITextField,
                                placeholder: String,
                                keyboardType: UIKeyboardType = .default,
                                autocapitalization: UITextAutocapitalizationType = .words) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.keyboardType = keyboardType
        field.autocapitalizationType = autocapitalization
        field.heightAnchor.constraint(equalToConstant: 44).isActive = true
        field.addTarget(self, action: #selector(validateForm), for: .editingChanged)
    }

    private func labeled(_ title: String, field: UIView) -> UIStackView {
        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .secondaryLabel

        let group = UIStackView(arrangedSubviews: [label, field])
        group.axis = .vertical
        group.spacing = 6
        return group
    }

    private func prefillFields() {
        nameField.text = profile.name
        lastNameField.text = profile.lastName
        userNameField.text = profile.userName
        phoneField.text = profile.phone
        bornDateField.text = profile.bornDate
        genreControl.selectedSegmentIndex = (profile.genre == .female) ? 1 : 0
    }

    @objc private func validateForm() {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespaces)
        let lastName = (lastNameField.text ?? "").trimmingCharacters(in: .whitespaces)
        let userName = (userNameField.text ?? "").trimmingCharacters(in: .whitespaces)
        saveButton.isEnabled = !name.isEmpty && !lastName.isEmpty && !userName.isEmpty
    }

    private func saveTapped() {
        view.endEditing(true)
        let updated = UserProfile(
            id: profile.id,
            name: (nameField.text ?? "").trimmingCharacters(in: .whitespaces),
            email: profile.email,
            lastName: (lastNameField.text ?? "").trimmingCharacters(in: .whitespaces),
            userName: (userNameField.text ?? "").trimmingCharacters(in: .whitespaces),
            phone: (phoneField.text ?? "").trimmingCharacters(in: .whitespaces),
            bornDate: (bornDateField.text ?? "").trimmingCharacters(in: .whitespaces),
            genre: genreControl.selectedSegmentIndex == 1 ? .female : .male
        )

        showLoader()
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { self.hideLoader() }
            do {
                try await self.userRepository.save(updated)
                self.onSaved(updated)
            } catch {
                let alert = UIAlertController(
                    title: "Error al guardar",
                    message: error.localizedDescription,
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
                self.present(alert, animated: true)
            }
        }
    }
}
