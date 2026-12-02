//
//  MediaVC.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

import UIKit

class MediaVC: UIViewController {

    @IBOutlet weak var movieContainerView: UIView!
    @IBOutlet weak var movieImageView: UIImageView!
    @IBOutlet weak var movieCountLabel: UILabel!
    
    @IBOutlet weak var bookContainerView: UIView!
    @IBOutlet weak var bookImageView: UIImageView!
    @IBOutlet weak var bookCountLabel: UILabel!
    
    // ✏️ ตัวแปรรับข้อมูลรายการที่ถูกกด (ตอนเทสรับเป็นชื่อเรื่อง String ก่อน พอต่อ DB ค่อยเปลี่ยนเป็น Item)
    var selectedTitle: String?

    override func viewDidLoad() {
        super.viewDidLoad()
            
        // ตั้งชื่อหัวข้อด้านบนตามเรื่องที่กดเข้ามา
        title = selectedTitle
    }
}
