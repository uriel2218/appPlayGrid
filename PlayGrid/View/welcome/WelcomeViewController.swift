import UIKit

class WelcomeViewController: UIViewController {
    private let presenter: WelcomePresenter
    
    @IBOutlet weak var loginButton: UIButton?
    @IBOutlet weak var signUpButton: UIButton?
    
    init(presenter: WelcomePresenter) {
        self.presenter = presenter
        super.init(nibName: "WelcomeViewController", bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    private func setupView() {
        loginButton?.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        
        if loginButton == nil {
            for subview in view.subviews {
                if let button = subview as? UIButton {
                    button.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
                }
            }
        }
    }
    
    @IBAction func loginButtonTapped(_ sender: Any) {
        presenter.showLogin()
    }
}
