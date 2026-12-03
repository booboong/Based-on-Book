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
    var forYouItems: [forYouItems] = []
    
    // ซ่อนแถบ nav เฉพาะหน้า Home
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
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
        
        // หา Database simulator
        if let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            print("Documents Path:", docsURL.path)
        }
    }
    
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

            let titleText: String
            let coverName: String

            if collectionView == trendingCollectionView {
                let item = trendingItems[indexPath.item]
                titleText = item.title
                coverName = item.cover
            } else {
                let item = forYouItems[indexPath.item]
                titleText = item.title
                coverName = item.cover
            }

            cell.titleLabel.text = titleText

            if let coverImage = UIImage(named: coverName) {
                cell.coverImageView.image = coverImage
                cell.coverImageView.contentMode = .scaleAspectFill
            } else {
                cell.coverImageView.image = UIImage(systemName: "book.closed.fill")
                cell.coverImageView.backgroundColor = .systemGray5
                cell.coverImageView.contentMode = .scaleAspectFit
            }

        return cell
    }
    
    // ทำงานเมื่อผู้ใช้กดเลือกการ์ดใบใดใบหนึ่ง
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let storyId: Int
        let storyTitle: String

        if collectionView == trendingCollectionView {
            let item = trendingItems[indexPath.item]
            storyId = item.storyId
            storyTitle = item.title
        } else {
            let item = forYouItems[indexPath.item]
            storyId = item.storyId
            storyTitle = item.title
    }

    // ❇️ เช็ค log
    print("Selected storyId: \(storyId) - \(storyTitle)")

    // เปิดหน้า MediaVC และส่ง storyId กับ title ข้ามไป
    if let mediaVC = storyboard?.instantiateViewController(withIdentifier: "MediaVC") as? MediaVC {
            mediaVC.selectedStoryId = storyId
            mediaVC.selectedStoryTitle = storyTitle
            navigationController?.pushViewController(mediaVC, animated: true)
        }
    }
}
