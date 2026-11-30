//
//  SignupVC.swift
//  Based on Book
//
//  Created by Onpreeya Arab on 30/11/2569 BE.
//

import UIKit

class SignupVC: UIViewController {

    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        passwordTextField.isSecureTextEntry = true
    }

    @IBAction func registerTapped(_ sender: UIButton) {
        let username = (usernameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text ?? ""

        guard !username.isEmpty, !password.isEmpty else {
            showAlert(title: "กรอกข้อมูลไม่ครบ", message: "กรุณากรอก Username และ Password ให้ครบถ้วน")
            return
        }

        let created = DatabaseManager.shared.signUp(username: username, password: password)
        if created, let userId = DatabaseManager.shared.login(username: username, password: password) {
            UserDefaults.standard.set(userId, forKey: "currentUserId")
            let alert = UIAlertController(
                title: "สมัครสมาชิกสำเร็จ",
                message: "สร้างบัญชีเรียบร้อยแล้ว",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "ตกลง", style: .default) { [weak self] _ in
                self?.goToMainScreen()
            })
            present(alert, animated: true)
        } else {
            showAlert(title: "สมัครสมาชิกไม่สำเร็จ", message: "ไม่สามารถสร้างบัญชีได้ อาจมีชื่อผู้ใช้นี้แล้ว")
        }
    }

    private func goToMainScreen() {
            if let mainVC = storyboard?.instantiateViewController(withIdentifier: "MainVC") {
                mainVC.modalPresentationStyle = .fullScreen
                present(mainVC, animated: true)
            }
        }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ตกลง", style: .default))
        present(alert, animated: true)
    }
}
