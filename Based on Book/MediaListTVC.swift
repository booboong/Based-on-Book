//
//  MediaListTVC.swift
//  Based on Book
//
//  Created by Boo Boong on 2/12/2569 BE.
//

import UIKit

class MediaListTVC: UITableViewController {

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

        // ตั้งค่าเรื่องย่อด้านบนสุด
        setupSynopsisHeader()

        // เปิดให้คำนวณความสูงของแต่ละแถวอัตโนมัติตามเนื้อหา (รองรับชื่อเรื่องหลายบรรทัด)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 170

        loadMediaData()
    }
    
    // คำนวณความสูงของ Header (View ที่ใส่ Synopsis Label) ให้ยืดหดตามบรรทัดข้อความอัตโนมัติ
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        guard let headerView = tableView.tableHeaderView else { return }
        
        // บังคับให้ระบบคำนวณขนาด Layout ของ Header ใหม่ตามความกว้างหน้าจอปัจจุบัน
        headerView.setNeedsLayout()
        headerView.layoutIfNeeded()
        
        let targetSize = CGSize(width: tableView.bounds.width, height: UIView.layoutFittingCompressedSize.height)
        let calculatedHeight = headerView.systemLayoutSizeFitting(targetSize).height
        
        // ถ้าความสูงเปลี่ยนไป ให้รีเฟรช Header ของ Table View ใหม่
        if headerView.frame.height != calculatedHeight {
            var frame = headerView.frame
            frame.size.height = calculatedHeight
            headerView.frame = frame
            tableView.tableHeaderView = headerView
        }
    }
    
    // ส่ง mediaType ไปให้ DatabaseManager เลือกดึงถูกหมวดและหยิบเฉพาะภาค/เล่ม 1
    private func setupSynopsisHeader() {
        if let synopsis = storySynopsis, !synopsis.isEmpty {
            synopsisLabel.text = synopsis
        } else if let sid = storyId {
            // ส่ง mediaType ("movie" หรือ "book") เข้าไปเช็กด้วย
            let fetchedSynopsis = DatabaseManager.shared.getSynopsisByStoryId(storyId: sid, mediaType: mediaType)
            synopsisLabel.text = fetchedSynopsis.isEmpty ? (storyTitle ?? "Synopsis") : fetchedSynopsis
        } else if let titleText = storyTitle, !titleText.isEmpty {
            synopsisLabel.text = titleText
        } else {
            synopsisLabel.text = "Synopsis"
        }
        
        synopsisLabel.numberOfLines = 0
    }
    
    // เลือกดึงข้อมูลหนังหรือหนังสือจาก SQLite ตาม mediaType ที่ได้รับมา
    private func loadMediaData() {
        if mediaType.lowercased() == "movie" {
            title = "Movie"
            items = DatabaseManager.shared.fetchMoviesForList(storyId: storyId)
        } else {
            title = "Book"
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
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "mediacell", for: indexPath) as? MediaListTVCell else {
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
        
        // ดึงหน้า DetailVC จาก Main.storyboard แล้วส่ง id กับประเภทสื่อข้ามไป
            let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)
            guard let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as? DetailVC else {
                print("หา DetailVC ไม่เจอ เช็ก Storyboard ID ใน Main.storyboard อีกที")
                return
            }

            detailVC.itemId = selected.id
            detailVC.isMovie = selected.isMovie
            navigationController?.pushViewController(detailVC, animated: true)
    }
}
