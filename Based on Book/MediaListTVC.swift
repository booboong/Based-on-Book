//
//  MediaListTVC.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

//
//  MediaListTVC.swift
//  Based on Book
//

import UIKit

class MediaListTVC: UITableViewController {

    // เชื่อม Label เรื่องย่อด้านบนตารางตาม Storyboard ของราชาหนู
    @IBOutlet weak var synopsisLabel: UILabel!

    // รับค่าประเภทสื่อที่ส่งมาจาก MediaVC ("movie" หรือ "book")
    var mediaType: String = "movie"
    // รับ storyId เพื่อกรองรายการที่ผูกกับเรื่องนั้น (ถ้าเป็น nil จะดึงรายการทั้งหมด)
    var storyId: Int?
    // รับชื่อเรื่องหลักเผื่อใช้ตั้งหัวข้อหรือแสดงเรื่องย่อ
    var storyTitle: String?
    // รับเรื่องย่อของเรื่องนั้น (ถ้ามีส่งมา)
    var storySynopsis: String?

    // เก็บรายการแถวข้อมูลที่จะนำไปแสดงใน Table View
    private var items: [MediaListRow] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        // ตั้งข้อความเรื่องย่อด้านบน (ถ้ามีส่งมาให้ใช้ค่านั้น ไม่งั้นใช้ชื่อเรื่องหรือข้อความเริ่มต้น)
        if let synopsis = storySynopsis, !synopsis.isEmpty {
            synopsisLabel.text = synopsis
        } else if let titleText = storyTitle, !titleText.isEmpty {
            synopsisLabel.text = titleText
        } else {
            synopsisLabel.text = "Synopsis"
        }
        synopsisLabel.numberOfLines = 0

        // เปิดให้คำนวณความสูงของแต่ละแถวอัตโนมัติตามเนื้อหา (รองรับชื่อเรื่องหลายบรรทัด)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 170

        loadMediaData()
    }

    // เลือกดึงข้อมูลหนังหรือหนังสือจาก SQLite ตาม mediaType ที่ได้รับมา
    private func loadMediaData() {
        if mediaType.lowercased() == "movie" {
            title = "Movies"
            items = DatabaseManager.shared.fetchMoviesForList(storyId: storyId)
        } else {
            title = "Books"
            items = DatabaseManager.shared.fetchBooksForList(storyId: storyId)
        }

        // โหลดข้อมูลใหม่ลง Table View หลังดึงข้อมูลเสร็จ
        tableView.reloadData()
    }

    // MARK: - Table view data source

    // จำนวน section ของตาราง (มี 1 section)
    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    // กำหนดจำนวนแถวทั้งหมดเท่ากับจำนวนข้อมูลใน items
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    // สร้างและกำหนดค่าให้แต่ละเซลล์ (MediaListTVCell) ตามตำแหน่ง indexPath
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "MediaListTVCell", for: indexPath) as? MediaListTVCell else {
            return UITableViewCell()
        }

        let item = items[indexPath.row]
        // ส่งข้อมูลให้ MediaListTVCell จัดการแสดงผลแต่ละช่อง
        cell.configure(with: item, index: indexPath.row)

        return cell
    }

    // ทำงานเมื่อผู้ใช้กดเลือกแถวใดแถวหนึ่งในตาราง
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // เอาไฮไลต์สีเทาของแถวออกหลังกดเสร็จ
        tableView.deselectRow(at: indexPath, animated: true)

        let selected = items[indexPath.row]
        print("กดเลือก: \(selected.title) (id: \(selected.id), isMovie: \(selected.isMovie))")
    }
}
