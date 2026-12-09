import UIKit

class PersonalInfoViewController: UIViewController {
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var lastNameTextField: UITextField!
    @IBOutlet weak var userNameTextField: UITextField!
    @IBOutlet weak var phoneTextField: UITextField!
    @IBOutlet weak var birthDateTextField: DatePickerTextField!
    @IBOutlet weak var genreSegmentedControl: UISegmentedControl!
    @IBOutlet weak var saveButton: UIButton!

    private let presenter: PersonalInfoPresenterProtocol?

    init(presenter: PersonalInfoPresenterProtocol? = nil) {
        self.presenter = presenter
        super.init(nibName: "PersonalInfoViewController", bundle: nil)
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
        setupImagePicker()
        setupTextFields()
        setupKeyboardDismissal()
        
        saveButton?.isEnabled = false
    }
    
    private func setupImagePicker() {
        profileImageView?.isUserInteractionEnabled = true
        profileImageView?.layer.cornerRadius = (profileImageView?.frame.height ?? 100) / 2
        profileImageView?.clipsToBounds = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(imageTapped))
        profileImageView?.addGestureRecognizer(tap)
    }
    
    private func setupTextFields() {
        [nameTextField, lastNameTextField, userNameTextField, phoneTextField, birthDateTextField].forEach { tf in
            tf?.delegate = self
            tf?.addTarget(self, action: #selector(formDidChange), for: .editingChanged)
        }
        
        birthDateTextField?.onDateSelected = { [weak self] _ in
            self?.formDidChange()
        }
    }
    
    private func setupKeyboardDismissal() {
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc private func imageTapped() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    @objc private func formDidChange() {
        presenter?.validateForm(
            name: nameTextField?.text ?? "",
            lastName: lastNameTextField?.text ?? "",
            userName: userNameTextField?.text ?? "",
            phone: phoneTextField?.text ?? "",
            bornDate: birthDateTextField?.text ?? ""
        )
    }
    
    @IBAction func saveTapped(_ sender: UIButton) {
        view.endEditing(true)
        let genre: UserGenre = (genreSegmentedControl?.selectedSegmentIndex == 1) ? .female : .male
        presenter?.saveProfile(
            name: nameTextField?.text ?? "",
            lastName: lastNameTextField?.text ?? "",
            userName: userNameTextField?.text ?? "",
            phone: phoneTextField?.text ?? "",
            bornDate: birthDateTextField?.text ?? "",
            genre: genre
        )
    }
}

extension PersonalInfoViewController: PersonalInfoView {
    func showLoading() {
        showLoader()
    }
    
    func hideLoading() {
        hideLoader()
    }
    
    func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
    
    func setSaveButtonEnabled(_ isEnabled: Bool) {
        saveButton?.isEnabled = isEnabled
    }
}

extension PersonalInfoViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        formDidChange()
    }
}

extension PersonalInfoViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let edited = info[.editedImage] as? UIImage {
            profileImageView?.image = edited
        } else if let original = info[.originalImage] as? UIImage {
            profileImageView?.image = original
        }
        picker.dismiss(animated: true)
    }
}
