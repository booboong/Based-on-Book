//
//  BookmarkVC.swift
//  Based on Book
//
//  Created by Boo Boong on 3/12/2569 BE.
//

import UIKit

class BookmarkVC: UIViewController {

    private enum BookmarkFilter: Int {
        case all = 0
        case movie = 1
        case book = 2
    }

    private var bookmarks: [BookmarkItemData] = []
    private var currentFilter: BookmarkFilter = .all

    @IBOutlet weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet weak var collectionView: UICollectionView!

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView?.dataSource = self
        collectionView?.delegate = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // ซ่อนแถบ Navigation Bar ด้านบนเฉพาะตอนอยู่หน้า Bookmark
        navigationController?.setNavigationBarHidden(true, animated: animated)
        loadBookmarks()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // เปิดแถบ Navigation Bar กลับมาเมื่อกดเข้าไปหน้า DetailVC (ปุ่ม Back จะได้ไม่หาย)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    @IBAction func filterChanged(_ sender: UISegmentedControl) {
        currentFilter = BookmarkFilter(rawValue: sender.selectedSegmentIndex) ?? .all
        loadBookmarks()
    }

    private func loadBookmarks() {
        let userId = UserDefaults.standard.integer(forKey: "currentUserId")
        guard userId > 0 else {
            bookmarks = []
            collectionView?.reloadData()
            return
        }

        let filterKey: String
        switch currentFilter {
        case .all:
            filterKey = "all"
        case .movie:
            filterKey = "movie"
        case .book:
            filterKey = "book"
        }

        bookmarks = DatabaseManager.shared.fetchBookmarks(userId: userId, filterType: filterKey)
        collectionView?.reloadData()
    }

    private func openDetail(for item: BookmarkItemData) {
        let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)
        guard let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as? DetailVC else {
            return
        }
        detailVC.itemId = item.itemId
        detailVC.isMovie = item.isMovie
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UICollectionViewDataSource & Delegate
extension BookmarkVC: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bookmarks.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "bookmarkcell", for: indexPath)
        let item = bookmarks[indexPath.item]

        // รอเพื่อนตั้ง Tag หรือ Custom Cell บน Storyboard ให้ตรงกัน
        if let coverImageView = cell.viewWithTag(100) as? UIImageView {
            coverImageView.image = UIImage(named: item.cover)
        }
        if let titleLabel = cell.viewWithTag(101) as? UILabel {
            titleLabel.text = item.title
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        openDetail(for: bookmarks[indexPath.item])
    }
}
