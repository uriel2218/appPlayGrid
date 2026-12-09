import UIKit

class WelcomeViewController: UIViewController {
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var signUpButton: UIButton!

    private let presenter: WelcomePresenter

    init(presenter: WelcomePresenter) {
        self.presenter = presenter
        super.init(nibName: "WelcomeViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupButtons()
    }

    private func setupButtons() {
        loginButton?.setTitle("Iniciar sesión", for: .normal)
        signUpButton?.setTitle("Registrarse", for: .normal)
        loginButton?.isEnabled = true
        loginButton?.isUserInteractionEnabled = true
        signUpButton?.isEnabled = true
        signUpButton?.isUserInteractionEnabled = true
    }

    @IBAction func showLogin(_ sender: UIButton) {
        presenter.showLogin()
    }

    @IBAction func showSignUp(_ sender: UIButton) {
        presenter.showSignUp()
    }
}
