//
//  HomeVC.swift
//  Based on Book
//
//  Created by Boo Boong on 1/12/2569 BE.
//

import UIKit

class HomeVC: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {

// 📌 ยังไม่ได้ทำ userdefault

    @IBOutlet weak var greetingLabel: UILabel!
    @IBOutlet weak var trendingCollectionView: UICollectionView!
    @IBOutlet weak var forYouCollectionView: UICollectionView!
    
    // ✏️ 1: เปลี่ยนจาก [String] เป็น Array ของ Struct จากไฟล์ Models.swift
    var trending = ["The Shawshank", "The Lord of the Rings"]
    var forYou = ["Dune", "The Matrix", "Interstellar", "The Green Mile"]
    
    // ซ่อนแถบ nav เฉพาะหน้า Home
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // ลงทะเบียน XIB ของการ์ดให้ใช้ร่วมกันทั้ง 2 ช่อง
        let nib = UINib(nibName: "CardCollectionVCell", bundle: nil)
        trendingCollectionView.register(nib, forCellWithReuseIdentifier: "cardcell")
        forYouCollectionView.register(nib, forCellWithReuseIdentifier: "cardcell")

        // เชื่อม DataSource และ Delegate
        trendingCollectionView.dataSource = self
        trendingCollectionView.delegate = self
        forYouCollectionView.dataSource = self
        forYouCollectionView.delegate = self
        
        // ✏️ 2: เรียกฟังก์ชันดึงข้อมูลจาก DatabaseManager
        // code เพิ่ม
    }
    
    // ✏️ 2 (ต่อ): ดึงข้อมูลผ่าน DatabaseManager.shared แล้วสั่งรีเฟรชหน้าจอ
    // code เพิ่ม

    // กำหนดจำนวนการ์ดแต่ละหมวด (Trending = 2 ใบ, For you = 4 ใบ)
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == trendingCollectionView {
            return trending.count
        } else {
            return forYou.count
        }
    }

    // ใส่ข้อมูลลงในการ์ดแต่ละใบ
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cardcell", for: indexPath) as! CardCollectionVCell
        
        // ✏️ 3: ดึงข้อมูลทีละชิ้นจาก Model มาใส่ชื่อเรื่องและรูปปกจริง
        let title = (collectionView == trendingCollectionView)
        ? trending[indexPath.item]
        : forYou[indexPath.item]

        cell.titleLabel.text = title
            
        // ✏️ 4: ดึงรูปปกจาก Assets (แก้ .coverImage ให้ตรงกับชื่อตัวแปรเก็บชื่อรูปใน Models.swift)
        cell.coverImageView.image = UIImage(systemName: "book.closed.fill")
        cell.coverImageView.backgroundColor = .systemGray5
        cell.coverImageView.contentMode = .scaleAspectFit

        return cell
    }
}
