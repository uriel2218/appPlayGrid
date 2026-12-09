import UIKit

class SignUpViewController: UIViewController {
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var emailErrorLabel: UILabel?
    @IBOutlet weak var passwordErrorLabel: UILabel?
    @IBOutlet weak var signUpButton: UIButton!

    private let presenter: SignUpPresenterProtocol?

    init(presenter: SignUpPresenterProtocol? = nil) {
        self.presenter = presenter
        super.init(nibName: "SignUpViewController", bundle: nil)
        self.presenter?.view = self
    }

    required init?(coder: NSCoder) {
        self.presenter = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        presenter?.view = self
        setupView()
    }
    
    private func setupView() {
        emailTextField?.delegate = self
        passwordTextField?.delegate = self
        
        emailTextField?.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        passwordTextField?.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        
        signUpButton?.isEnabled = false
    }
    
    @objc private func textDidChange() {
        presenter?.fieldsDidChange(email: emailTextField?.text ?? "",
                                   password: passwordTextField?.text ?? "")
    }

    @IBAction func signUpTapped(_ sender: UIButton) {
        view.endEditing(true)
        presenter?.signUp(email: emailTextField?.text ?? "", password: passwordTextField?.text ?? "")
    }
    
    @IBAction func requestLogin(_ sender: UIButton) {
        presenter?.requestLogin()
    }
}

extension SignUpViewController: SignUpView {
    func showEmailError(message: String?) {
        emailErrorLabel?.text = message
        emailErrorLabel?.isHidden = (message == nil || message?.isEmpty == true)
    }
    
    func showPasswordError(message: String?) {
        passwordErrorLabel?.text = message
        passwordErrorLabel?.isHidden = (message == nil || message?.isEmpty == true)
    }
    
    func setSignUpButtonEnabled(_ isEnabled: Bool) {
        signUpButton?.isEnabled = isEnabled
    }
    
    func showLoading() {
        showLoader()
    }
    
    func hideLoading() {
        hideLoader()
    }
    
    func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error de Registro", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}

extension SignUpViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == emailTextField {
            presenter?.emailDidEndEditing(textField.text ?? "")
        } else if textField == passwordTextField {
            presenter?.passwordDidEndEditing(textField.text ?? "")
        }
    }
}
