//
//  MediaVC.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

import UIKit

class MediaVC: UIViewController {
    
    @IBOutlet weak var movieContainerView: UIView!
    @IBOutlet weak var movieImageView: UIImageView!
    @IBOutlet weak var movieCountLabel: UILabel!
    
    @IBOutlet weak var bookContainerView: UIView!
    @IBOutlet weak var bookImageView: UIImageView!
    @IBOutlet weak var bookCountLabel: UILabel!
    
    

    // ตัวแปรรับข้อมูลรายการที่ถูกกดมาจากหน้าก่อนหน้า (รองรับทั้งส่ง Movies ทั้งก้อน และส่งเฉพาะ storyId + title)
        var selectedStory: Movies?
        var selectedStoryId: Int?
        var selectedStoryTitle: String?
        
        // ดึงค่า storyId ปัจจุบันมาใช้งาน (ถ้าส่ง selectedStoryId มาตรง ๆ ให้ใช้ค่านั้นก่อน ไม่งั้นดึงจาก selectedStory)
        private var currentStoryId: Int {
            return selectedStoryId ?? selectedStory?.storyId ?? 0
        }
        
        // ดึงชื่อเรื่องปัจจุบันมาใช้งาน
        private var currentStoryTitle: String {
            return selectedStoryTitle ?? selectedStory?.title ?? ""
        }
        
        override func viewDidLoad() {
            super.viewDidLoad()
            
            // ตั้งชื่อหัวข้อด้านบน Navigation Bar ตามชื่อเรื่องที่กดเข้ามา
            title = currentStoryTitle
            
            // เปิดให้แตะกล่องฝั่งหนังและฝั่งหนังสือได้
            setupTapGestures()
        }
        
        // ผูก UITapGestureRecognizer ให้ทั้ง 2 กล่อง เพื่อให้กดเข้าไปดูรายการต่อได้
        private func setupTapGestures() {
            movieContainerView.isUserInteractionEnabled = true
            bookContainerView.isUserInteractionEnabled = true
            
            let movieTap = UITapGestureRecognizer(target: self, action: #selector(movieAreaTapped))
            movieContainerView.addGestureRecognizer(movieTap)
            
            let bookTap = UITapGestureRecognizer(target: self, action: #selector(bookAreaTapped))
            bookContainerView.addGestureRecognizer(bookTap)
        }
        
        // ฟังก์ชันกลางสำหรับเปิดหน้า MediaListTVC พร้อมส่งประเภท ("movie" หรือ "book") และข้อมูลเรื่องปัจจุบันไปด้วย
        private func openMediaList(type: String) {
            // ค้นหา View Controller ที่ตั้ง Storyboard ID เป็น "MediaListTVC" จาก Main.storyboard
            guard let listTVC = storyboard?.instantiateViewController(withIdentifier: "MediaListTVC") as? MediaListTVC else {
                print("หา MediaListTVC ไม่เจอ เช็ก Storyboard ID ใน Identity Inspector อีกทีครับ")
                return
            }

            // ส่งค่าประเภทสื่อ ("movie" / "book"), รหัสเรื่องหลัก และชื่อเรื่องไปให้หน้า MediaListTVC
            listTVC.mediaType = type
            listTVC.storyId = currentStoryId > 0 ? currentStoryId : nil
            listTVC.storyTitle = currentStoryTitle

            // เลื่อนไปหน้า MediaListTVC ผ่าน Navigation Controller
            navigationController?.pushViewController(listTVC, animated: true)
        }

        // ทำงานเมื่อแตะกล่องหมวดหนัง -> ส่ง type = "movie" ไปเปิดหน้า MediaListTVC
        @objc private func movieAreaTapped() {
            print("กดหมวดหนัง -> storyId: \(currentStoryId) - \(currentStoryTitle)")
            openMediaList(type: "movie")
        }

        // ทำงานเมื่อแตะกล่องหมวดหนังสือ -> ส่ง type = "book" ไปเปิดหน้า MediaListTVC
        @objc private func bookAreaTapped() {
            print("กดหมวดหนังสือ -> storyId: \(currentStoryId) - \(currentStoryTitle)")
            openMediaList(type: "book")
        }
    }
