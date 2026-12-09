//
//  RestorePasswordViewController.swift
//  PlayGrid
//

import UIKit
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

class RestorePasswordViewController: UIViewController {
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var restoreButton: UIButton!

    private let validator: LoginValidatorProtocol = LoginValidator()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Recuperar contraseña"
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @IBAction func restoreTapped(_ sender: UIButton) {
        view.endEditing(true)
        let email = (emailTextField?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if let error = validator.validateEmail(email) {
            showErrorAlert(title: "Correo inválido", message: error.message)
            return
        }

        showLoader()
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { self.hideLoader() }
            do {
                #if canImport(FirebaseAuth)
                try await Auth.auth().sendPasswordReset(withEmail: email)
                #endif
                let alert = UIAlertController(
                    title: "Correo enviado",
                    message: "Si existe una cuenta asociada a \(email), recibirás un enlace para restablecer tu contraseña.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { [weak self] _ in
                    self?.navigationController?.popViewController(animated: true)
                })
                self.present(alert, animated: true)
            } catch {
                self.showErrorAlert(title: "No se pudo enviar", message: error.localizedDescription)
            }
        }
    }
}
