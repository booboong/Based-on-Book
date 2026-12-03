//
//  MediaListTVCell.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

import UIKit

class MediaListTVCell: UITableViewCell {

    // เชื่อม UI elements ภายในแต่ละแถวของตารางจาก Storyboard
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var coverImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var yearRatingLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // จัดรูปปกให้เต็มกรอบสวยงามและไม่ล้นขอบตั้งแต่เริ่มสร้างเซลล์
        coverImageView.contentMode = .scaleAspectFill
        coverImageView.clipsToBounds = true
        titleLabel.numberOfLines = 0
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

    // ใส่ข้อมูลของแต่ละแถวลงใน Outlet ของเซลล์
    func configure(with item: MediaListRow, index: Int) {
        // แสดงลำดับที่เริ่มจาก 1
        numberLabel.text = "\(index + 1)"

        // แสดงชื่อเรื่อง
        titleLabel.text = item.title

        // จัดรูปแบบปีและเรตติ้งให้ตรงกับหน้าตาใน Storyboard เช่น "2027 - ★ 9.3/10"
        yearRatingLabel.text = "\(item.year) - ★ \(item.rating)"

        // แสดงความยาวของหนัง (เช่น "2h 9m") หรือจำนวนหน้าของหนังสือ
        durationLabel.text = item.hour

        // โหลดรูปปกจาก Assets ตามชื่อไฟล์ ถ้าไม่เจอให้ใช้ SF Symbol แทนชั่วคราว
        if let img = UIImage(named: item.cover) {
            coverImageView.image = img
        } else {
            coverImageView.image = UIImage(systemName: item.isMovie ? "film" : "book.closed")
        }
    }
}
