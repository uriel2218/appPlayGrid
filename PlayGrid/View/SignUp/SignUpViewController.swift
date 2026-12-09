//
//  SignUpViewController.swift
//  PlayGrid
//

import UIKit

class SignUpViewController: UIViewController {

    private let presenter: SignUpPresenterProtocol?

    init(presenter: SignUpPresenterProtocol? = nil) {
        self.presenter = presenter
        super.init(nibName: "SignUpViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.presenter = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
    }
}
