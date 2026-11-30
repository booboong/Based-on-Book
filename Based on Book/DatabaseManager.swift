//
//  DatabaseManager.swift
//  Based on Book
//
//  Created by Onpreeya Arab on 30/11/2569 BE.
//

import Foundation
import SQLite3

class DatabaseManager {
    static let shared = DatabaseManager()
    private var db: OpaquePointer?
    private let dbName = "BoB.sqlite"

    private init() {
        openDatabase()
    }

    private func openDatabase() {
        let fm = FileManager.default
        guard let docURL = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let targetURL = docURL.appendingPathComponent(dbName)
        print("DB path:", targetURL.path)

        if !fm.fileExists(atPath: targetURL.path) {
            let parts = dbName.components(separatedBy: ".")
            if parts.count == 2,
               let bundlePath = Bundle.main.path(forResource: parts[0], ofType: parts[1]) {
                try? fm.copyItem(atPath: bundlePath, toPath: targetURL.path)
            }
        }

        if sqlite3_open(targetURL.path, &db) != SQLITE_OK {
            print("เปิดฐานข้อมูลไม่สำเร็จ")
        }
    }

    private func readText(_ stmt: OpaquePointer?, _ col: Int32) -> String {
        if let cStr = sqlite3_column_text(stmt, col) {
            return String(cString: cStr)
        }
        return ""
    }

    // สมัครสมาชิก (ปริ้นต์ยืนยันผล + จำนวนแถวในตาราง Users)
        func signUp(username: String, password: String) -> Bool {
            let sql = "INSERT INTO Users (username, password) VALUES (?, ?);"
            var stmt: OpaquePointer?
            var ok = false
            if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
                sqlite3_bind_text(stmt, 1, (username as NSString).utf8String, -1, nil)
                sqlite3_bind_text(stmt, 2, (password as NSString).utf8String, -1, nil)
                if sqlite3_step(stmt) == SQLITE_DONE {
                    ok = true
                    print("SignUp OK -> username:", username, "| total users:", countUsers())
                } else {
                    print("SignUp step error:", String(cString: sqlite3_errmsg(db)))
                }
            } else {
                print("SignUp prepare error:", String(cString: sqlite3_errmsg(db)))
            }
            sqlite3_finalize(stmt)
            return ok
        }

        private func countUsers() -> Int {
            var stmt: OpaquePointer?
            var total = 0
            if sqlite3_prepare_v2(db, "SELECT COUNT(*) FROM Users;", -1, &stmt, nil) == SQLITE_OK {
                if sqlite3_step(stmt) == SQLITE_ROW {
                    total = Int(sqlite3_column_int(stmt, 0))
                }
            }
            sqlite3_finalize(stmt)
            return total
        }


    // ล็อกอิน (คืนค่า userId ถ้าผ่าน)
    func login(username: String, password: String) -> Int? {
        let sql = "SELECT user_id FROM Users WHERE username = ? AND password = ?;"
        var stmt: OpaquePointer?
        var userId: Int?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, (username as NSString).utf8String, -1, nil)
            sqlite3_bind_text(stmt, 2, (password as NSString).utf8String, -1, nil)
            if sqlite3_step(stmt) == SQLITE_ROW {
                userId = Int(sqlite3_column_int(stmt, 0))
            }
        }
        sqlite3_finalize(stmt)
        return userId
    }

    // ลบบัญชี + ลบ Fav ของ user นั้นด้วย
    func deleteAccount(userId: Int) -> Bool {
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, "DELETE FROM Favorites WHERE user_id = ?;", -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            sqlite3_step(stmt)
        }
        sqlite3_finalize(stmt)

        var ok = false
        if sqlite3_prepare_v2(db, "DELETE FROM Users WHERE user_id = ?;", -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            ok = sqlite3_step(stmt) == SQLITE_DONE
        }
        sqlite3_finalize(stmt)
        return ok
    }

    // ดึงหนังเทรนดิ้ง (เรียงตามจำนวนคนกด Fav)
    func getTrendingMovies() -> [Movies] {
        let sql = """
        SELECT m.movie_id, m.story_id, m.title, m.part, m.release, m.rating,
               m.hour, m.age, m.genre, m.synopsis, m.writer, m.director,
               m.director_wiki, m.cover, m.video
        FROM Movies m
        LEFT JOIN Favorites f ON m.movie_id = f.item_id AND f.type = 'movie'
        GROUP BY m.movie_id
        ORDER BY COUNT(f.user_id) DESC, m.movie_id ASC;
        """
        var stmt: OpaquePointer?
        var list: [Movies] = []
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                list.append(Movies(
                    movieId: Int(sqlite3_column_int(stmt, 0)),
                    storyId: Int(sqlite3_column_int(stmt, 1)),
                    title: readText(stmt, 2),
                    part: Int(sqlite3_column_int(stmt, 3)),
                    release: Int(sqlite3_column_int(stmt, 4)),
                    rating: sqlite3_column_double(stmt, 5),
                    hour: readText(stmt, 6),
                    age: readText(stmt, 7),
                    genre: readText(stmt, 8),
                    synopsis: readText(stmt, 9),
                    writer: readText(stmt, 10),
                    director: readText(stmt, 11),
                    directorWiki: readText(stmt, 12),
                    cover: readText(stmt, 13),
                    video: readText(stmt, 14)
                ))
            }
        }
        sqlite3_finalize(stmt)
        return list
    }

    // ดึงหนังสือเทรนดิ้ง (เรียงตามจำนวนคนกด Fav)
    func getTrendingBooks() -> [Books] {
        let sql = """
        SELECT b.book_id, b.story_id, b.title, b.volume, b.publish, b.rating,
               b.page, b.age, b.genre, b.synopsis, b.writer, b.writer_wiki, b.cover
        FROM Books b
        LEFT JOIN Favorites f ON b.book_id = f.item_id AND f.type = 'book'
        GROUP BY b.book_id
        ORDER BY COUNT(f.user_id) DESC, b.book_id ASC;
        """
        var stmt: OpaquePointer?
        var list: [Books] = []
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                list.append(Books(
                    bookId: Int(sqlite3_column_int(stmt, 0)),
                    storyId: Int(sqlite3_column_int(stmt, 1)),
                    title: readText(stmt, 2),
                    volume: Int(sqlite3_column_int(stmt, 3)),
                    publish: Int(sqlite3_column_int(stmt, 4)),
                    rating: sqlite3_column_double(stmt, 5),
                    page: readText(stmt, 6),
                    age: readText(stmt, 7),
                    genre: readText(stmt, 8),
                    synopsis: readText(stmt, 9),
                    writer: readText(stmt, 10),
                    writerWiki: readText(stmt, 11),
                    cover: readText(stmt, 12)
                ))
            }
        }
        sqlite3_finalize(stmt)
        return list
    }

    // เช็กว่ากด Fav หรือยัง
    func isFavorite(userId: Int, itemId: Int, type: String) -> Bool {
        let sql = "SELECT 1 FROM Favorites WHERE user_id = ? AND item_id = ? AND type = ?;"
        var stmt: OpaquePointer?
        var exists = false
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            sqlite3_bind_int(stmt, 2, Int32(itemId))
            sqlite3_bind_text(stmt, 3, (type as NSString).utf8String, -1, nil)
            exists = sqlite3_step(stmt) == SQLITE_ROW
        }
        sqlite3_finalize(stmt)
        return exists
    }

    // กดสลับ Fav (คืนค่า true = เซฟแล้ว, false = ยกเลิกแล้ว)
    @discardableResult
    func toggleFavorite(userId: Int, itemId: Int, type: String) -> Bool {
        if isFavorite(userId: userId, itemId: itemId, type: type) {
            var stmt: OpaquePointer?
            if sqlite3_prepare_v2(db, "DELETE FROM Favorites WHERE user_id = ? AND item_id = ? AND type = ?;", -1, &stmt, nil) == SQLITE_OK {
                sqlite3_bind_int(stmt, 1, Int32(userId))
                sqlite3_bind_int(stmt, 2, Int32(itemId))
                sqlite3_bind_text(stmt, 3, (type as NSString).utf8String, -1, nil)
                sqlite3_step(stmt)
            }
            sqlite3_finalize(stmt)
            return false
        } else {
            var stmt: OpaquePointer?
            if sqlite3_prepare_v2(db, "INSERT INTO Favorites (user_id, item_id, type) VALUES (?, ?, ?);", -1, &stmt, nil) == SQLITE_OK {
                sqlite3_bind_int(stmt, 1, Int32(userId))
                sqlite3_bind_int(stmt, 2, Int32(itemId))
                sqlite3_bind_text(stmt, 3, (type as NSString).utf8String, -1, nil)
                sqlite3_step(stmt)
            }
            sqlite3_finalize(stmt)
            return true
        }
    }
}
