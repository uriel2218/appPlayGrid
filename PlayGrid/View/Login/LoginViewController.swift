import UIKit

class LoginViewController: UIViewController {
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var passwordErrorLabel: UILabel?
    @IBOutlet weak var emailErrorLabel: UILabel?

    private let presenter: LoginPresenter
    
    init(presenter: LoginPresenter) {
        self.presenter = presenter
        super.init(nibName: "LoginViewController", bundle: nil)
        self.presenter.view = self
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        presenter.view = self
        setupView()
    }
    
    private func setupView() {
        emailTextField?.delegate = self
        passwordTextField?.delegate = self
        
        emailTextField?.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        passwordTextField?.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        
        loginButton?.isEnabled = false
    }
    
    @objc private func textDidChange() {
        presenter.fieldsDidChange(email: emailTextField?.text ?? "",
                                  password: passwordTextField?.text ?? "")
    }

    @IBAction func requestLogin(_ sender: UIButton) {
        view.endEditing(true)
        presenter.login(email: emailTextField?.text ?? "", password: passwordTextField?.text ?? "")
    }
    
    @IBAction func forgotPasswordTapped(_ sender: UIButton) {
        presenter.forgotPasswordTapped()
    }
    
    @IBAction func signUpTapped(_ sender: UIButton) {
        presenter.signUpTapped()
    }
}

extension LoginViewController: LoginView {
    func showEmailError(message: String?) {
        emailErrorLabel?.text = message
        emailErrorLabel?.isHidden = (message == nil || message?.isEmpty == true)
    }
    
    func showPasswordError(message: String?) {
        passwordErrorLabel?.text = message
        passwordErrorLabel?.isHidden = (message == nil || message?.isEmpty == true)
    }
    
    func setLoginButtonEnabled(_ isEnabled: Bool) {
        loginButton?.isEnabled = isEnabled
    }
    
    func showLoading() {
        showLoader()
    }
    
    func hideLoading() {
        hideLoader()
    }
    
    func manageLoader(_ isLoading: Bool) {
        isLoading ? showLoader() : hideLoader()
    }
    
    func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error de Inicio de Sesión", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}

extension LoginViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == emailTextField {
            presenter.emailDidEndEditing(textField.text ?? "")
        } else if textField == passwordTextField {
            presenter.passwordDidEndEditing(textField.text ?? "")
        }
    }
}
