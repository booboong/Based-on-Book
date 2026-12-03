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
    
    // ดึงค่า storyId ปัจจุบันมาใช้งาน (ถ้าส่ง selectedStoryId มาตรง ๆ ให้ใช้ค่านั้นก่อน ไม่งั้นดึงจาก selectedStory)
    private var currentStoryId: Int {
        return selectedStoryId ?? selectedStory?.storyId ?? 0
    }
    
    // ดึงชื่อเรื่องปัจจุบันมาใช้งาน
    private var currentStoryTitle: String {
        // 1. ถ้าส่ง selectedStory มาทั้งก้อน ให้หยิบค่า .serie มาใช้ก่อน (ถ้าไม่มีค่อยใช้ .title)
        if let serieName = selectedStory?.serie, !serieName.isEmpty {
            return serieName
        }
        // 2. ถ้าส่งมาแค่ storyId (เช่น กดจาก TrendingVC) ให้ไปดึงชื่อ serie จาก DatabaseManager
        if currentStoryId > 0 {
            let fetchedSerie = DatabaseManager.shared.getSerieByStoryId(storyId: currentStoryId)
            if !fetchedSerie.isEmpty {
                return fetchedSerie
            }
        }
        return selectedStoryTitle ?? selectedStory?.title ?? ""
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ตั้งชื่อหัวข้อด้านบน Navigation Bar ตามชื่อเรื่องที่กดเข้ามา
        title = currentStoryTitle
        
        // เปิดให้แตะกล่องฝั่งหนังและฝั่งหนังสือได้
        setupTapGestures()
        
        // โหลดรูปปกและจำนวนภาค/เล่มของเรื่องที่กดเข้ามา
        loadMediaSummary()
    }
    
    // เรียก setupNavigationTitleColor() ทุกครั้งที่เปิดเข้ามาหน้า MediaVC
        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            setupNavigationTitleColor()
        }
    
    // คืนค่าสี Title กลับเป็นสีปกติของระบบเมื่อกดออกจากหน้านี้ (หน้าถัดไปจะได้ไม่ติดสีนี้ตามไปด้วย)
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        resetNavigationTitleColor()
    }
        
    // ดึงสีจาก Assets มาใส่ให้ Navigation Bar Title
    private func setupNavigationTitleColor() {
        guard let navBar = navigationController?.navigationBar else { return }
        
        let customColor = UIColor(named: "BG White") ?? .white
        
        let appearance = navBar.standardAppearance.copy()
        appearance.titleTextAttributes = [.foregroundColor: customColor]
        
        navBar.standardAppearance = appearance
        navBar.scrollEdgeAppearance = appearance
        navBar.compactAppearance = appearance
    }
        
    // คืนค่าสี Title กลับเป็นค่าเริ่มต้น (.label)
    private func resetNavigationTitleColor() {
        guard let navBar = navigationController?.navigationBar else { return }
        
        let appearance = navBar.standardAppearance.copy()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.label]
        
        navBar.standardAppearance = appearance
        navBar.scrollEdgeAppearance = appearance
        navBar.compactAppearance = appearance
    }
    
    // ดึงข้อมูลหนังและหนังสือจาก Database ตาม currentStoryId มาอัปเดตหน้าจอแทนค่าตัวอย่าง
    private func loadMediaSummary() {
        guard currentStoryId > 0 else { return }
        
        // 1. ดึงรายการหนังและหนังสือของเรื่องนี้จาก DatabaseManager
        let movies = DatabaseManager.shared.fetchMoviesForList(storyId: currentStoryId)
        let books = DatabaseManager.shared.fetchBooksForList(storyId: currentStoryId)
        
        // 2. อัปเดตฝั่ง Movie: เปลี่ยนป้ายจำนวนภาค (part/parts) และดึงรูปปกหนังภาคแรกมาแสดง
        movieCountLabel.text = "\(movies.count) \(movies.count > 1 ? "parts" : "part")"
        if let firstMovieCover = movies.first?.cover, let movieImg = UIImage(named: firstMovieCover) {
            movieImageView.image = movieImg
            movieImageView.contentMode = .scaleAspectFill
        }
        
        // 3. อัปเดตฝั่ง Book: เปลี่ยนป้ายจำนวนเล่ม (volume/volumes) และดึงรูปปกหนังสือเล่มแรกมาแสดง
        bookCountLabel.text = "\(books.count) \(books.count > 1 ? "volumes" : "volume")"
        if let firstBookCover = books.first?.cover, let bookImg = UIImage(named: firstBookCover) {
            bookImageView.image = bookImg
            bookImageView.contentMode = .scaleAspectFill
        }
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
    
    // ❇️ เช็ค log
    @objc private func movieAreaTapped() {
        print("กดหมวดหนัง -> storyId: \(currentStoryId) - \(currentStoryTitle)")
        openMediaList(type: "movie")
    }
    
    @objc private func bookAreaTapped() {
        print("กดหมวดหนังสือ -> storyId: \(currentStoryId) - \(currentStoryTitle)")
        openMediaList(type: "book")
    }
}
