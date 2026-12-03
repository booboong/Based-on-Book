//
//  ExploreVC.swift
//  Based on Book
//
//  Created by Onpreeya Arab on 3/12/2569 BE.
//

import UIKit

//
//  ExploreVC.swift
//  Based on Book
//

import UIKit

class ExploreVC: UIViewController {

    private enum ExploreFilter: Int {
        case all = 0
        case movie = 1
        case book = 2
    }

    private var items: [ExploreItemData] = []
    private var currentFilter: ExploreFilter = .all
    private var searchText: String = ""

    // เตรียม @IBOutlet ไว้ให้เพื่อนลากเชื่อมบน Main.storyboard
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet weak var collectionView: UICollectionView!

    override func viewDidLoad() {
        super.viewDidLoad()
        searchBar?.delegate = self
        collectionView?.dataSource = self
        collectionView?.delegate = self
        loadExploreItems()
    }

    // เตรียม @IBAction ให้เพื่อนลากเชื่อมกับ Segmented Control (All / Movie / Book)
    @IBAction func filterChanged(_ sender: UISegmentedControl) {
        currentFilter = ExploreFilter(rawValue: sender.selectedSegmentIndex) ?? .all
        loadExploreItems()
    }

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

    private func navigate(with selected: ExploreItemData) {
        let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)

        if currentFilter == .all {
            // โหมด All ไป MediaListTVC
            guard let listVC = storyboard.instantiateViewController(withIdentifier: "MediaListTVC") as? MediaListTVC else {
                return
            }
            listVC.storyId = selected.storyId
            listVC.storyTitle = selected.title
            listVC.mediaType = "All"
            navigationController?.pushViewController(listVC, animated: true)
        } else {
            // โหมด Movie / Book ไป DetailVC ตรง ๆ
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
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
        loadExploreItems()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - UICollectionViewDataSource & Delegate
extension ExploreVC: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreCell", for: indexPath)
        let item = items[indexPath.item]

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
        navigate(with: items[indexPath.item])
    }
}
