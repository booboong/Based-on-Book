//
//  AccountVC.swift
//  Based on Book
//
//  Created by Boo Boong on 3/12/2569 BE.
//

import UIKit

extension UIViewController {

    @IBAction func profileTapped(_ sender: UIButton) {
        let currentUserId = UserDefaults.standard.integer(forKey: "currentUserId")
        var displayName = "บัญชีผู้ใช้"
        if currentUserId > 0, let user = DatabaseManager.shared.getUserById(userId: currentUserId) {
            displayName = user.username
        }

        // สร้างป๊อปอัปมาตรฐานของ iOS (แตะพื้นที่ว่างข้างนอกเพื่อปิดได้เลย ไม่ต้องสร้าง View เพิ่ม)
        let actionSheet = UIAlertController(title: displayName, message: nil, preferredStyle: .actionSheet)

        // ปุ่ม Log Out
        actionSheet.addAction(UIAlertAction(title: "Log Out", style: .default) { [weak self] _ in
            UserDefaults.standard.removeObject(forKey: "currentUserId")
            self?.goToLoginScreen()
        })

        // ปุ่ม Delete Account (ตัวหนังสือสีแดง + มีถามยืนยันอีกรอบ)
        actionSheet.addAction(UIAlertAction(title: "Delete Account", style: .destructive) { [weak self] _ in
            let confirm = UIAlertController(
                title: "ลบบัญชีผู้ใช้",
                message: "ยืนยันการลบบัญชีและรายการโปรดทั้งหมดถาวรใช่หรือไม่?",
                preferredStyle: .alert
            )
            confirm.addAction(UIAlertAction(title: "ยกเลิก", style: .cancel))
            confirm.addAction(UIAlertAction(title: "ลบบัญชี", style: .destructive) { _ in
                if currentUserId > 0 {
                    _ = DatabaseManager.shared.deleteUser(userId: currentUserId)
                }
                UserDefaults.standard.removeObject(forKey: "currentUserId")
                self?.goToLoginScreen()
            })
            self?.present(confirm, animated: true)
        })

        // รองรับกรณีรันบน iPad เพื่อไม่ให้แอปแครช
        if let popover = actionSheet.popoverPresentationController {
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }

        present(actionSheet, animated: true)
    }

    private func goToLoginScreen() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            window.rootViewController = storyboard.instantiateViewController(withIdentifier: "NavVC")
            window.makeKeyAndVisible()
        }
    }
}
