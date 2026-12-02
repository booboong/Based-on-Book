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
    
    // ตัวแปรรับข้อมูลรายการที่ถูกกด (รองรับทั้งส่ง Movies ทั้งก้อน และส่งเฉพาะ storyId + title)
    var selectedStory: Movies?
    var selectedStoryId: Int?
    var selectedStoryTitle: String?
    
    private var currentStoryId: Int {
        return selectedStoryId ?? selectedStory?.storyId ?? 0
    }
    
    private var currentStoryTitle: String {
        return selectedStoryTitle ?? selectedStory?.title ?? ""
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ตั้งชื่อหัวข้อด้านบนตามเรื่องที่กดเข้ามา
        title = currentStoryTitle
        
        // เปิดให้แตะครึ่งบนและครึ่งล่างได้
        setupTapGestures()
    }
    
    // เพิ่มฟังก์ชันผูก UITapGestureRecognizer ให้ทั้ง 2 กล่อง
    private func setupTapGestures() {
        movieContainerView.isUserInteractionEnabled = true
        bookContainerView.isUserInteractionEnabled = true
        
        let movieTap = UITapGestureRecognizer(target: self, action: #selector(movieAreaTapped))
        movieContainerView.addGestureRecognizer(movieTap)
        
        let bookTap = UITapGestureRecognizer(target: self, action: #selector(bookAreaTapped))
        bookContainerView.addGestureRecognizer(bookTap)
    }
    
    // ❇️ เช็ค log
    @objc private func movieAreaTapped() {
        print("กดหมวดหนัง -> storyId: \(currentStoryId) - \(currentStoryTitle)")
    }
    
    @objc private func bookAreaTapped() {
        print("กดหมวดหนังสือ -> storyId: \(currentStoryId) - \(currentStoryTitle)")
    }
}
