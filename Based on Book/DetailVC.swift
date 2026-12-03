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

    // ตัวแปรสำหรับเก็บผู้เล่นวิดีโอและปุ่มเล่นในหน้าปัจจุบัน
    private weak var playButtonView: UIView?
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?

    @IBOutlet weak var bgImageView: UIImageView!
    @IBOutlet weak var coverImageView: UIImageView!

    @IBOutlet weak var bookmarkButtonOutlet: UIButton!
    @IBAction func bookmarkButton(_ sender: Any) {
        // เดี๋ยวมาเติม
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

    @IBAction func playButton(_ sender: Any) {
        // เก็บอ้างอิงปุ่มเล่นเผื่อซ่อนตอนเล่นวิดีโอ
        if playButtonView == nil, let btnView = sender as? UIView {
            playButtonView = btnView
        }

        // เล่น/หยุดวิดีโอได้เฉพาะกรณีที่เป็น Movie และมีข้อมูลหนัง
        guard isMovie, let movie = movieDetail else { return }
        playVideoInPlace(videoName: movie.video)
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
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopVideoPlayer()
    }

    // ซ่อน/แสดงส่วนที่แตกต่างกันระหว่าง Movie และ Book
    private func configureModeVisibility() {
        streamingStackView.isHidden = !isMovie
        directorStackView.isHidden = !isMovie
        publisherStackView.isHidden = isMovie
        authorLabel.isHidden = isMovie
        if !isMovie {
            playButtonView?.isHidden = true
        }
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
        ratingShow.setTitle("\(movie.rating)", for: .normal)
        durationShow.setTitle(movie.hour, for: .normal)
        ageGenraLabel.text = "\(movie.age) • \(movie.genre)"
        synopsisLabel.text = movie.synopsis
        directorLabel.text = movie.director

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
        ratingShow.setTitle("\(book.rating)", for: .normal)
        durationShow.setTitle(book.page, for: .normal)
        ageGenraLabel.text = "\(book.age) • \(book.genre)"
        synopsisLabel.text = book.synopsis
        publisherLabel.text = book.publisher
        authorLabel.text = book.writer
    }

    // เล่น/หยุดวิดีโอในหน้าเดิมแบบสั้น ๆ ด้วย AVPlayer + AVPlayerLayer
    private func playVideoInPlace(videoName: String) {
        // กดซ้ำตอนเล่นอยู่เพื่อหยุดและถอด player ออก
        if player != nil {
            stopVideoPlayer()
            return
        }

        let trimmedName = videoName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        // หาไฟล์วิดีโอจาก URL หรือจาก Bundle
        let url: URL?
        if let parsedURL = URL(string: trimmedName), parsedURL.scheme != nil {
            url = parsedURL
        } else {
            let nsName = trimmedName as NSString
            let ext = nsName.pathExtension.isEmpty ? "mp4" : nsName.pathExtension
            let baseName = nsName.pathExtension.isEmpty ? trimmedName : nsName.deletingPathExtension
            url = Bundle.main.url(forResource: baseName, withExtension: ext)
        }

        guard let targetURL = url else { return }

        let newPlayer = AVPlayer(url: targetURL)
        let layer = AVPlayerLayer(player: newPlayer)
        layer.frame = view.bounds
        layer.videoGravity = .resizeAspect
        view.layer.addSublayer(layer)

        self.player = newPlayer
        self.playerLayer = layer
        playButtonView?.isHidden = true
        newPlayer.play()
    }

    // หยุดเล่นวิดีโอและคืนสถานะปุ่มเล่น
    private func stopVideoPlayer() {
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        playerLayer = nil
        player = nil
        if isMovie {
            playButtonView?.isHidden = false
        }
    }
}
