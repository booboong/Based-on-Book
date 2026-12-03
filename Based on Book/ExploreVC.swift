//
//  ExploreVC.swift
//  Based on Book
//
//  Created by Boo Boong on 3/12/2569 BE.
//

import UIKit

class ExploreVC: UIViewController {

    // ตัวเลือกหมวดหมู่สำหรับ Segmented Control (เรียงตามลำดับปุ่ม 0, 1, 2)
    private enum ExploreFilter: Int {
        case all = 0
        case movie = 1
        case book = 2
    }

    // ตัวแปรเก็บรายการข้อมูลที่ดึงมาจาก Database, หมวดหมู่ปัจจุบัน และคำที่พิมพ์ค้นหา
    private var items: [ExploreItemData] = []
    private var currentFilter: ExploreFilter = .all
    private var searchText: String = ""

    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet weak var collectionView: UICollectionView!

    // ทำงานครั้งแรกเมื่อโหลดหน้าจอเสร็จ: ตั้งค่า Delegate/DataSource และโหลดข้อมูลเริ่มต้น
    override func viewDidLoad() {
        super.viewDidLoad()
        searchBar?.delegate = self
        collectionView?.dataSource = self
        collectionView?.delegate = self
        loadExploreItems()
    }

    // ซ่อนแถบ Navigation Bar ด้านบนเฉพาะตอนที่อยู่หน้า Explore
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    // สั่งเปิดแถบ Navigation Bar กลับมาเมื่อกดเปลี่ยนไปหน้าอื่น (หน้าถัดไปจะได้มีปุ่ม Back)
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // ทำงานเมื่อผู้ใช้กดสลับแถบ All / Movie / Book
    @IBAction func filterChanged(_ sender: UISegmentedControl) {
        currentFilter = ExploreFilter(rawValue: sender.selectedSegmentIndex) ?? .all
        loadExploreItems()
    }

    // ดึงข้อมูลจาก SQLite (DatabaseManager) ตามหมวดหมู่และคำค้นหา แล้วรีเฟรชตาราง
    private func loadExploreItems() {
        switch currentFilter {
        case .all:
            items = DatabaseManager.shared.fetchExploreAll(keyword: searchText)
        case .movie:
            items = DatabaseManager.shared.fetchExploreMovies(keyword: searchText)
        case .book:
            items = DatabaseManager.shared.fetchExploreBooks(keyword: searchText)
        }
        collectionView?.reloadData()
    }

    // จัดการการเปลี่ยนหน้าเมื่อกดเลือกการ์ด 1 ใบ
    private func navigate(with selected: ExploreItemData) {
        let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)

        if currentFilter == .all {
            // ถ้าเลือกดูหมวด All -> ส่งไปหน้า MediaListTVC เพื่อดูรายการหนัง/หนังสือทั้งหมดของเรื่องนั้น
            guard let mediaVC = storyboard.instantiateViewController(withIdentifier: "MediaVC") as? MediaVC else {
                    print("หา MediaVC ไม่เจอ เช็ก Storyboard ID ใน Main.storyboard อีกที")
                    return
            }
            mediaVC.selectedStoryId = selected.storyId
            mediaVC.selectedStoryTitle = selected.title
            navigationController?.pushViewController(mediaVC, animated: true)
        } else {
            // ถ้ากรองเฉพาะ Movie หรือ Book อยู่แล้ว -> ส่งข้ามไปหน้า DetailVC โดยตรง
            guard let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as? DetailVC else {
                return
            }
            detailVC.itemId = selected.id
            detailVC.isMovie = selected.isMovie
            navigationController?.pushViewController(detailVC, animated: true)
        }
    }
}

// MARK: - UISearchBarDelegate
extension ExploreVC: UISearchBarDelegate {
    // กรองข้อมูลใหม่ทันทีทุกครั้งที่พิมพ์หรือลบตัวอักษรในช่องค้นหา
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
        loadExploreItems()
    }

    // ซ่อนคีย์บอร์ดเมื่อผู้ใช้กดปุ่ม Search บนแป้นพิมพ์
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - UICollectionViewDataSource & Delegate
extension ExploreVC: UICollectionViewDataSource, UICollectionViewDelegate {

    // กำหนดจำนวนการ์ดทั้งหมดที่จะแสดงตามจำนวนข้อมูลใน items
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    // ดึงแม่พิมพ์การ์ด "explorecell" มาใส่รูปปก (Tag 100) และชื่อเรื่อง (Tag 101)
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "explorecell", for: indexPath)
        let item = items[indexPath.item]

        if let coverImageView = cell.viewWithTag(100) as? UIImageView {
            coverImageView.image = UIImage(named: item.cover)
        }
        if let titleLabel = cell.viewWithTag(101) as? UILabel {
            titleLabel.text = item.title
        }

        return cell
    }

    // ทำงานเมื่อผู้ใช้แตะเลือกการ์ดใบใดใบหนึ่ง -> เรียกฟังก์ชัน navigate เพื่อเปลี่ยนหน้า
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        navigate(with: items[indexPath.item])
    }
}
