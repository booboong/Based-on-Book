//
//  HomeVC.swift
//  Based on Book
//
//  Created by Boo Boong on 1/12/2569 BE.
//

import UIKit

class HomeVC: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {

    @IBOutlet weak var greetingLabel: UILabel!
    @IBOutlet weak var trendingCollectionView: UICollectionView!
    @IBOutlet weak var forYouCollectionView: UICollectionView!
    
    var trendingItems: [Movies] = []
    var forYouItems: [Movies] = []
    
    // ซ่อนแถบ nav เฉพาะหน้า Home
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupGreeting()
        loadHomeData()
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

    func setupGreeting() {
        let currentUserId = UserDefaults.standard.integer(forKey: "currentUserId")
        if currentUserId > 0, let user = DatabaseManager.shared.getUserById(userId: currentUserId) {
            greetingLabel.text = "Hello, \(user.username)!"
        } else {
            greetingLabel.text = "Hello, Reader!"
        }
    }

    func loadHomeData() {
        let currentUserId = UserDefaults.standard.integer(forKey: "currentUserId")
        trendingItems = DatabaseManager.shared.getTrending(limit: 6)
        trendingCollectionView.reloadData()

        forYouItems = DatabaseManager.shared.getForYou(userId: currentUserId, limit: 4)
        forYouCollectionView.reloadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return (collectionView == trendingCollectionView) ? trendingItems.count : forYouItems.count
        }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cardcell", for: indexPath) as! CardCollectionVCell
            let item = (collectionView == trendingCollectionView) ? trendingItems[indexPath.item] : forYouItems[indexPath.item]

            cell.titleLabel.text = item.title

            if let coverImage = UIImage(named: item.cover) {
                cell.coverImageView.image = coverImage
                cell.coverImageView.contentMode = .scaleAspectFill
            } else {
                cell.coverImageView.image = UIImage(systemName: "book.closed.fill")
                cell.coverImageView.backgroundColor = .systemGray5
                cell.coverImageView.contentMode = .scaleAspectFit
            }

            return cell
        }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            let selectedStory = (collectionView == trendingCollectionView) ? trendingItems[indexPath.item] : forYouItems[indexPath.item]
            // ❇️ เช็ค log
            print("Selected storyId: \(selectedStory.storyId) - \(selectedStory.title)")
        }
    
    // ✏️ ทำงานเมื่อผู้ใช้กดเลือกการ์ดใบใดใบหนึ่ง
//    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        // 1. ดึงข้อมูลของใบที่ถูกกด (✏️ พอต่อ DB แล้วเปลี่ยนเป็นดึงจาก trendingItems / forYouItems)
//        let chosenTitle = (collectionView == trendingCollectionView)
//        ? trendingItems[indexPath.item]
//        : forYouItems[indexPath.item]
//
//        // 2. เรียกหน้า MediaVC จาก Storyboard ID
//        if let mediaVC = storyboard?.instantiateViewController(withIdentifier: "MediaVC") as? MediaVC {
//            mediaVC.selectedTitle = chosenTitle // ส่งข้อมูลข้ามหน้าไปให้ MediaVC
//            navigationController?.pushViewController(mediaVC, animated: true)
//        }
//    }
}
