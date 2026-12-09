//
//  DatePickerTextField.swift
//  PlayGrid
//

import UIKit

class DatePickerTextField: UITextField {
    let datePicker = UIDatePicker()
    var onDateSelected: ((Date) -> Void)?
    
    private var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "es_MX")
        return formatter
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupDatePicker()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupDatePicker()
    }

    private func setupDatePicker() {
        datePicker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        }
        inputView = datePicker

        let toolbar = UIToolbar()
        toolbar.sizeToFit()

        let cancelButton = UIBarButtonItem(title: "Cancelar", style: .plain, target: self, action: #selector(cancelPressed))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Listo", style: .done, target: self, action: #selector(donePressed))

        toolbar.setItems([cancelButton, flexSpace, doneButton], animated: false)
        inputAccessoryView = toolbar
    }

    @objc private func cancelPressed() {
        resignFirstResponder()
    }

    @objc private func donePressed() {
        text = dateFormatter.string(from: datePicker.date)
        onDateSelected?(datePicker.date)
        resignFirstResponder()
    }

    override func caretRect(for position: UITextPosition) -> CGRect {
        return .zero
    }

    override func selectionRects(for range: UITextRange) -> [UITextSelectionRect] {
        return []
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        return false
    }
}
