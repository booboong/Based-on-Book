//
//  DetailVC.swift
//  Based on Book
//
//  Created by Boo Boong on 3/12/2569 BE.
//

import UIKit
import AVKit
import AVFoundation

class DetailVC: UIViewController {

    // รับค่าจากหน้าก่อนหน้า (เช่น MediaListTVC)
    var itemId: Int?
    var isMovie: Bool = true
    
    // เก็บข้อมูลรายละเอียดที่ดึงมาจาก DatabaseManager แยกตามประเภท
    private var movieDetail: MovieDetailData?
    private var bookDetail: BookDetailData?
    
    @IBOutlet weak var bgImageView: UIImageView!
    @IBOutlet weak var coverImageView: UIImageView!
    
    @IBOutlet weak var bookmarkButtonOutlet: UIButton!
    @IBAction func bookmarkButton(_ sender: Any) {
        let userId = UserDefaults.standard.integer(forKey: "currentUserId")
            guard userId > 0, let currentItemId = itemId else {
                print("ไม่พบ userId หรือ itemId — เช็กว่าล็อกอินแล้วหรือยัง")
                return
            }

            let type = isMovie ? "movie" : "book"
            // สั่งบันทึก/ยกเลิกใน SQLite ผ่านฟังก์ชันที่เพื่อนเขียนไว้ใน DatabaseManager
            DatabaseManager.shared.toggleFavorite(userId: userId, itemId: currentItemId, type: type)
            // อัปเดตหน้าตาไอคอนปุ่มทันที
            updateBookmarkButtonUI()
    }
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var creatorButtonOutlet: UIButton!
    @IBAction func creatorButton(_ sender: Any) {
        // หนังใช้ directorWiki / หนังสือใช้ writerWiki จากฐานข้อมูล
        let wikiURLString = isMovie ? (movieDetail?.directorWiki ?? "") : (bookDetail?.writerWiki ?? "")
        guard !wikiURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let url = URL(string: wikiURLString) else {
            return
        }
        UIApplication.shared.open(url)
    }
    
    @IBOutlet weak var yearShow: UIButton!
    @IBOutlet weak var ratingShow: UIButton!
    @IBOutlet weak var durationShow: UIButton!
    
    @IBOutlet weak var ageGenraLabel: UILabel!
    @IBOutlet weak var synopsisLabel: UILabel!
    
    @IBOutlet weak var playButtonOutlet: UIButton!
    @IBAction func playButton(_ sender: Any) {
        // เล่นวิดีโอได้เฉพาะตอนเป็น Movie และมีชื่อไฟล์วิดีโอ
        guard isMovie, let movie = movieDetail else { return }
        presentTrailerPlayer(videoName: movie.video)
    }
    
    @IBOutlet weak var streamingStackView: UIStackView!
    @IBOutlet weak var streamingImage1: UIImageView!
    @IBOutlet weak var streamingImage2: UIImageView!
    @IBOutlet weak var streamingImage3: UIImageView!
    @IBOutlet weak var streamingImage4: UIImageView!
    
    @IBOutlet weak var publisherStackView: UIStackView!
    @IBOutlet weak var publisherLabel: UILabel!
    
    @IBOutlet weak var directorStackView: UIStackView!
    @IBOutlet weak var directorLabel: UILabel!
    
    @IBOutlet weak var authorLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureModeVisibility()
        loadDetailData()
        updateBookmarkButtonUI()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    private func updateBookmarkButtonUI() {
        let userId = UserDefaults.standard.integer(forKey: "currentUserId")
        let type = isMovie ? "movie" : "book"
        let isBookmarked = (userId > 0 && itemId != nil)
        ? DatabaseManager.shared.isFavorite(userId: userId, itemId: itemId!, type: type)
        : false
        
        // สลับสถานะระหว่าง Default (false = bookmark) กับ Selected (true = bookmark.fill)
        bookmarkButtonOutlet?.isSelected = isBookmarked
    }

    // ซ่อน/แสดงส่วนที่แตกต่างกันระหว่าง Movie และ Book
    private func configureModeVisibility() {
        streamingStackView.isHidden = !isMovie
        directorStackView.isHidden = !isMovie
        publisherStackView.isHidden = isMovie
        
        // แสดงปุ่ม Play เฉพาะตอนเป็น Movie (ถ้าเป็น Book จะซ่อนทันที)
            playButtonOutlet?.isHidden = !isMovie
        }

    // โหลดข้อมูลรายละเอียดตามประเภท (Movie หรือ Book) และ itemId
    private func loadDetailData() {
        guard let id = itemId else { return }

        if isMovie {
            guard let movie = DatabaseManager.shared.fetchMovieDetail(movieId: id) else { return }
            movieDetail = movie
            bindMovieData(movie)
        } else {
            guard let book = DatabaseManager.shared.fetchBookDetail(bookId: id) else { return }
            bookDetail = book
            bindBookData(book)
        }
    }

    // ผูกข้อมูล Movie ลงหน้าจอ
    private func bindMovieData(_ movie: MovieDetailData) {
        bgImageView.image = UIImage(named: movie.cover)
        coverImageView.image = UIImage(named: movie.cover)
        titleLabel.text = movie.title
        creatorButtonOutlet.setTitle(movie.director, for: .normal)
        yearShow.setTitle("\(movie.release)", for: .normal)
        ratingShow.setTitle("★ \(movie.rating)/10", for: .normal)
        durationShow.setTitle(movie.hour, for: .normal)
        ageGenraLabel.text = "\(movie.age) • \(movie.genre)"
        synopsisLabel.text = movie.synopsis
        directorLabel.text = movie.director
        authorLabel.text = movie.writer

        let streamingViews = [streamingImage1, streamingImage2, streamingImage3, streamingImage4]
        let trimmedPlatform = movie.platform.trimmingCharacters(in: .whitespacesAndNewlines)

        // ถ้าไม่มีแพลตฟอร์มหรือเป็น "None" ให้ซ่อนรูปทั้งหมดและซ่อน stackView
        if trimmedPlatform.isEmpty || trimmedPlatform.caseInsensitiveCompare("None") == .orderedSame {
            streamingViews.forEach { $0?.isHidden = true }
            streamingStackView.isHidden = true
            return
        }

        streamingStackView.isHidden = false
        let platformNames = trimmedPlatform
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0.caseInsensitiveCompare("None") != .orderedSame }

        // แสดงรูปแพลตฟอร์มสตรีมมิ่งตามชื่อ asset ในคอลัมน์ platform
        for (index, imageView) in streamingViews.enumerated() {
            if index < platformNames.count {
                imageView?.image = UIImage(named: platformNames[index])
                imageView?.isHidden = false
            } else {
                imageView?.isHidden = true
            }
        }
    }

    // ผูกข้อมูล Book ลงหน้าจอ
    private func bindBookData(_ book: BookDetailData) {
        bgImageView.image = UIImage(named: book.cover)
        coverImageView.image = UIImage(named: book.cover)
        titleLabel.text = book.title
        creatorButtonOutlet.setTitle(book.writer, for: .normal)
        yearShow.setTitle("\(book.publish)", for: .normal)
        ratingShow.setTitle("★ \(book.rating)/5", for: .normal)
        durationShow.setTitle(book.page, for: .normal)
        ageGenraLabel.text = "\(book.age) • \(book.genre)"
        synopsisLabel.text = book.synopsis
        publisherLabel.text = book.publisher
        authorLabel.text = book.writer
    }
    
    // เปิดหน้าเล่นวิดีโอพื้นหลังดำเต็มจอ พร้อมปุ่มหยุดและปุ่มปิด (X)
    private func presentTrailerPlayer(videoName: String) {
        let cleanName = videoName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else {
            print("ไม่มีชื่อไฟล์วิดีโอในฐานข้อมูล")
            return
        }
        
        // แยกชื่อไฟล์กับนามสกุล (รองรับทั้งใส่ .mp4 มาใน DB และไม่ใส่นามสกุล)
        let nsName = cleanName as NSString
        let fileName = nsName.deletingPathExtension
        let fileExt = nsName.pathExtension.isEmpty ? "mp4" : nsName.pathExtension
        
        guard let videoURL = Bundle.main.url(forResource: fileName, withExtension: fileExt) else {
            print("หาไฟล์วิดีโอ \(fileName).\(fileExt) ในโปรเจกต์ไม่เจอ")
            return
        }
        
        // สร้าง AVPlayerViewController (มีพื้นหลังดำ ปุ่ม Play/Pause แถบเวลา และปุ่ม X ปิดครบในตัว)
        let player = AVPlayer(url: videoURL)
        let playerVC = AVPlayerViewController()
        playerVC.player = player
        playerVC.modalPresentationStyle = .overFullScreen
        
        // เด้งทับขึ้นมาบนหน้าปัจจุบัน แล้วสั่งเล่นอัตโนมัติทันที
        present(playerVC, animated: true) {
            player.play()
        }
    }
}
