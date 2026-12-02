//
//  LoginVC.swift
//  Based on Book
//
//  Created by Onpreeya Arab on 30/11/2569 BE.
//

import UIKit

class LoginVC: UIViewController {

    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var signUpLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        passwordTextField.isSecureTextEntry = true

        // เปิดให้ Label กดได้
        signUpLabel.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(signUpLabelTapped))
        signUpLabel.addGestureRecognizer(tap)
    }

    @objc private func signUpLabelTapped() {
        guard let signupVC = storyboard?.instantiateViewController(withIdentifier: "SignupVC") as? SignupVC else {
            print("หา SignupVC ไม่เจอ เช็ก Storyboard ID ใน Identity Inspector อีกทีครับ")
            return
        }
        navigationController?.pushViewController(signupVC, animated: true)
    }

    @IBAction func loginTapped(_ sender: UIButton) {
        let username = (usernameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text ?? ""

        guard !username.isEmpty, !password.isEmpty else {
            showAlert(title: "กรอกข้อมูลไม่ครบ", message: "กรุณากรอก Username และ Password ให้ครบถ้วน")
            return
        }

        if let userId = DatabaseManager.shared.login(username: username, password: password) {
            UserDefaults.standard.set(userId, forKey: "currentUserId")
            goToMainScreen()
        } else {
            showAlert(title: "เข้าสู่ระบบไม่สำเร็จ", message: "Username หรือ Password ไม่ถูกต้อง")
        }
    }

    private func goToMainScreen() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first {
                   let storyboard = UIStoryboard(name: "Main", bundle: nil)
                   window.rootViewController = storyboard.instantiateViewController(withIdentifier: "MainVC")
                   window.makeKeyAndVisible()
               }
//            if let mainVC = storyboard?.instantiateViewController(withIdentifier: "MainVC") {
//                mainVC.modalPresentationStyle = .fullScreen
//                present(mainVC, animated: true)
//            }
        }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ตกลง", style: .default))
        present(alert, animated: true)
    }
}
