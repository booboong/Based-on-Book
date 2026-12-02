//
//  TrendingVC.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

import UIKit

class TrendingVC: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {

    @IBOutlet weak var trendingCollectionView: UICollectionView!
    
    // ✏️ 1: เปลี่ยนจาก [String] เป็น Array ของ Struct จากไฟล์ Models.swift
    var trendingItems = [
            "The Shawshank",
            "The Lord of the Rings",
            "Dune",
            "The Matrix",
            "Interstellar",
            "The Green Mile"
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()

        let nib = UINib(nibName: "CardCollectionVCell", bundle: nil)
        trendingCollectionView.register(nib, forCellWithReuseIdentifier: "cardcell")

        trendingCollectionView.dataSource = self
        trendingCollectionView.delegate = self
        
        // ✏️ 2: เรียกฟังก์ชันดึงข้อมูลจาก DatabaseManager
        // code เพิ่ม
    }
    
    // ✏️ 2 (ต่อ): ดึงข้อมูลผ่าน DatabaseManager.shared แล้วสั่งรีเฟรชหน้าจอ
    // code เพิ่ม
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return trendingItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cardcell", for: indexPath) as! CardCollectionVCell
        
        // ✏️ 3: ดึงข้อมูลทีละชิ้นจาก Model มาใส่ชื่อเรื่องและรูปปกจริง & แก้ให้ชื่อตัวแปรตรง
        cell.titleLabel.text = trendingItems[indexPath.item]
        cell.coverImageView.image = UIImage(systemName: "play.rectangle.fill")
        cell.coverImageView.backgroundColor = .systemGray5
        cell.coverImageView.contentMode = .scaleAspectFit

        return cell
    }
}
