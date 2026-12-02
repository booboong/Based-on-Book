//
//  TrendingVC.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

import UIKit

class TrendingVC: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {
    
    @IBOutlet weak var trendingCollectionView: UICollectionView!
    
    // ตัวแปรเก็บข้อมูลรายการ Trending ที่ดึงมาจากฐานข้อมูล
    var trendingItems: [Movies] = []
    
    // ทำงานครั้งเดียวตอนโหลดหน้าจอขึ้นมาครั้งแรก
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ลงทะเบียนไฟล์ออกแบบการ์ด (CardCollectionVCell.xib) ให้ CollectionView รู้จัก
        let nib = UINib(nibName: "CardCollectionVCell", bundle: nil)
        trendingCollectionView.register(nib, forCellWithReuseIdentifier: "cardcell")
        
        // กำหนดให้ TrendingVC เป็นตัวจัดการข้อมูล (dataSource) และการกดเลือก (delegate)
        trendingCollectionView.dataSource = self
        trendingCollectionView.delegate = self
    }
    
    // ทำงานทุกครั้งก่อนที่หน้าจอนี้จะแสดงขึ้นมา
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // เรียกโหลดข้อมูลล่าสุดทุกครั้งที่เปิดเข้ามาหน้านี้
        loadTrendingData()
    }
    
    // ดึงข้อมูล Trending 6 อันดับแรกจาก SQLite แล้วสั่งให้ CollectionView วาดการ์ดใหม่
    func loadTrendingData() {
        trendingItems = DatabaseManager.shared.getTrending(limit: 6)
        trendingCollectionView.reloadData()
    }
    
    // บอก CollectionView ว่าต้องสร้างการ์ดทั้งหมดกี่ใบ (ตามจำนวนข้อมูลใน trendingItems)
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return trendingItems.count
    }
    
    // กำหนดหน้าตาและข้อมูลของการ์ดแต่ละใบตามตำแหน่ง (indexPath)
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // ดึง Cell ต้นแบบมาใช้งานซ้ำเพื่อประหยัดหน่วยความจำ
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cardcell", for: indexPath) as! CardCollectionVCell
        // ดึงข้อมูลเรื่องที่ตรงกับลำดับของการ์ดใบนี้
        let item = trendingItems[indexPath.item]
        
        // ใส่ชื่อเรื่องลงใน Label ของการ์ด
        cell.titleLabel.text = item.title
        
        // ค้นหารูปปกจาก Assets ตามชื่อในฐานข้อมูล ถ้าเจอให้แสดงเต็มกรอบ
        if let coverImage = UIImage(named: item.cover) {
            cell.coverImageView.image = coverImage
            cell.coverImageView.contentMode = .scaleAspectFill
        } else {
            // ถ้าหารูปไม่เจอ ให้ใช้ไอคอนหนังสือสำรองแทน
            cell.coverImageView.image = UIImage(systemName: "book.closed.fill")
            cell.coverImageView.backgroundColor = .systemGray5
            cell.coverImageView.contentMode = .scaleAspectFit
        }
        
        return cell
    }
    
    // ทำงานเมื่อผู้ใช้กดจิ้มที่การ์ดใบใดใบหนึ่ง
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // เก็บข้อมูลเรื่องที่ถูกกดเลือก
        let selectedStory = trendingItems[indexPath.item]
        // แสดง Log ใน Console ของ Xcode เพื่อเช็กค่าที่ส่งไป
        print("Selected Trending storyId: \(selectedStory.storyId) - \(selectedStory.title)")
        
        // เปิดหน้า MediaVC และส่ง storyId กับ storyTitle ข้ามไปแสดงรายละเอียด
        if let mediaVC = storyboard?.instantiateViewController(withIdentifier: "MediaVC") as? MediaVC {
            mediaVC.selectedStoryId = selectedStory.storyId
            mediaVC.selectedStoryTitle = selectedStory.title
            navigationController?.pushViewController(mediaVC, animated: true)
        }
    }
}
