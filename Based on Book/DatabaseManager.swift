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
                    serie: readText(stmt, 2),
                    title: readText(stmt, 3),
                    part: Int(sqlite3_column_int(stmt, 4)),
                    release: Int(sqlite3_column_int(stmt, 5)),
                    rating: sqlite3_column_double(stmt, 6),
                    hour: readText(stmt, 7),
                    age: readText(stmt, 8),
                    genre: readText(stmt, 9),
                    synopsis: readText(stmt, 10),
                    platform: readText(stmt, 11),
                    writer: readText(stmt, 12),
                    director: readText(stmt, 13),
                    directorWiki: readText(stmt, 14),
                    cover: readText(stmt, 15),
                    video: readText(stmt, 16)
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
                    serie: readText(stmt, 2),
                    title: readText(stmt, 3),
                    volume: Int(sqlite3_column_int(stmt, 4)),
                    publish: Int(sqlite3_column_int(stmt, 5)),
                    rating: sqlite3_column_double(stmt, 6),
                    page: readText(stmt, 7),
                    age: readText(stmt, 8),
                    genre: readText(stmt, 9),
                    synopsis: readText(stmt, 10),
                    publisher: readText(stmt, 11),
                    writer: readText(stmt, 12),
                    writerWiki: readText(stmt, 13),
                    cover: readText(stmt, 14)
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
    
    func getUserById(userId: Int) -> Users? {
        let sql = "SELECT user_id, username, password FROM Users WHERE user_id = ? LIMIT 1;"
        var stmt: OpaquePointer?
        var user: Users?
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            if sqlite3_step(stmt) == SQLITE_ROW {
                user = Users(
                    userId: Int(sqlite3_column_int(stmt, 0)),
                    username: readText(stmt, 1),
                    password: readText(stmt, 2)
                )
            }
        }
        sqlite3_finalize(stmt)
        return user
    }
    
    func getTrending(limit: Int = 6) -> [Movies] {
        let sql = """
        WITH StoryScores AS (
            SELECT story_id, SUM(fav_count) AS total_fav
            FROM (
                SELECT m.story_id, COUNT(f.user_id) AS fav_count
                FROM Movies m
                LEFT JOIN Favorites f ON m.movie_id = f.item_id AND f.type = 'movie'
                GROUP BY m.story_id
                UNION ALL
                SELECT b.story_id, COUNT(f.user_id) AS fav_count
                FROM Books b
                LEFT JOIN Favorites f ON b.book_id = f.item_id AND f.type = 'book'
                GROUP BY b.story_id
            )
            GROUP BY story_id
        )
        SELECT m.movie_id, m.story_id, m.serie, m.title, m.part, m.release, m.rating,
               m.hour, m.age, m.genre, m.synopsis, m.platform, m.writer, m.director,
               m.director_wiki, m.cover, m.video
        FROM StoryScores s
        JOIN Movies m ON m.story_id = s.story_id AND m.part = 1
        ORDER BY s.total_fav DESC, m.rating DESC, s.story_id ASC
        LIMIT ?;
        """
        var stmt: OpaquePointer?
        var list: [Movies] = []
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(limit))
            while sqlite3_step(stmt) == SQLITE_ROW {
                list.append(Movies(
                    movieId: Int(sqlite3_column_int(stmt, 0)),
                    storyId: Int(sqlite3_column_int(stmt, 1)),
                    serie: readText(stmt, 2),
                    title: readText(stmt, 3),
                    part: Int(sqlite3_column_int(stmt, 4)),
                    release: Int(sqlite3_column_int(stmt, 5)),
                    rating: sqlite3_column_double(stmt, 6),
                    hour: readText(stmt, 7),
                    age: readText(stmt, 8),
                    genre: readText(stmt, 9),
                    synopsis: readText(stmt, 10),
                    platform: readText(stmt, 11),
                    writer: readText(stmt, 12),
                    director: readText(stmt, 13),
                    directorWiki: readText(stmt, 14),
                    cover: readText(stmt, 15),
                    video: readText(stmt, 16)
                ))
            }
        }
        sqlite3_finalize(stmt)
        return list
    }
    
    func getForYou(userId: Int, limit: Int = 6) -> [forYouItems] {
        let topGenreSql = """
        SELECT genre, COUNT(*) AS cnt
        FROM (
            SELECT m.genre FROM Favorites f JOIN Movies m ON f.item_id = m.movie_id AND f.type = 'movie' WHERE f.user_id = ?
            UNION ALL
            SELECT b.genre FROM Favorites f JOIN Books b ON f.item_id = b.book_id AND f.type = 'book' WHERE f.user_id = ?
        )
        GROUP BY genre ORDER BY cnt DESC LIMIT 1;
        """
        var genreStmt: OpaquePointer?
        var favoriteGenre: String?
        
        if sqlite3_prepare_v2(db, topGenreSql, -1, &genreStmt, nil) == SQLITE_OK {
            sqlite3_bind_int(genreStmt, 1, Int32(userId))
            sqlite3_bind_int(genreStmt, 2, Int32(userId))
            if sqlite3_step(genreStmt) == SQLITE_ROW {
                favoriteGenre = readText(genreStmt, 0)
            }
        }
        sqlite3_finalize(genreStmt)
        
        func fetchItems(sql: String, bind: (OpaquePointer?) -> Void) -> [forYouItems] {
            var stmt: OpaquePointer?
            var rows: [forYouItems] = []
            if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
                bind(stmt)
                while sqlite3_step(stmt) == SQLITE_ROW {
                    rows.append(forYouItems(
                        itemId: Int(sqlite3_column_int(stmt, 0)),
                        storyId: Int(sqlite3_column_int(stmt, 1)),
                        type: readText(stmt, 2),
                        title: readText(stmt, 3),
                        cover: readText(stmt, 4),
                        rating: sqlite3_column_double(stmt, 5)
                    ))
                }
            }
            sqlite3_finalize(stmt)
            return rows
        }
        
        if let genre = favoriteGenre, !genre.isEmpty {
            let keywords = genre
                .components(separatedBy: CharacterSet(charactersIn: " ,"))
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            
            if let firstWord = keywords.first {
                let pattern = "%\(firstWord)%"
                let sql = """
                SELECT item_id, story_id, type, title, cover, rating
                FROM (
                    SELECT movie_id AS item_id, story_id, 'movie' AS type, title, cover, rating
                    FROM Movies
                    WHERE genre LIKE ?
                    UNION ALL
                    SELECT book_id AS item_id, story_id, 'book' AS type, title, cover, rating
                    FROM Books
                    WHERE genre LIKE ?
                )
                ORDER BY rating DESC
                LIMIT ?;
                """
                let matched = fetchItems(sql: sql) { stmt in
                    sqlite3_bind_text(stmt, 1, (pattern as NSString).utf8String, -1, nil)
                    sqlite3_bind_text(stmt, 2, (pattern as NSString).utf8String, -1, nil)
                    sqlite3_bind_int(stmt, 3, Int32(limit))
                }
                if !matched.isEmpty { return matched }
            }
        }
        
        let fallbackSql = """
        SELECT item_id, story_id, type, title, cover, rating
        FROM (
            SELECT movie_id AS item_id, story_id, 'movie' AS type, title, cover, rating FROM Movies
            UNION ALL
            SELECT book_id AS item_id, story_id, 'book' AS type, title, cover, rating FROM Books
        )
        ORDER BY rating DESC
        LIMIT ?;
        """
        return fetchItems(sql: fallbackSql) { stmt in
            sqlite3_bind_int(stmt, 1, Int32(limit))
        }
    }
    
    // ลบบัญชีผู้ใช้และรายการโปรดทั้งหมดของ userId นั้นออกจาก SQLite
    func deleteUser(userId: Int) -> Bool {
        let deleteFavSql = "DELETE FROM Favorites WHERE user_id = ?;"
        var favStmt: OpaquePointer?
        if sqlite3_prepare_v2(db, deleteFavSql, -1, &favStmt, nil) == SQLITE_OK {
            sqlite3_bind_int(favStmt, 1, Int32(userId))
            sqlite3_step(favStmt)
        }
        sqlite3_finalize(favStmt)

        let deleteUserSql = "DELETE FROM Users WHERE user_id = ?;"
        var userStmt: OpaquePointer?
        var success = false
        if sqlite3_prepare_v2(db, deleteUserSql, -1, &userStmt, nil) == SQLITE_OK {
            sqlite3_bind_int(userStmt, 1, Int32(userId))
            if sqlite3_step(userStmt) == SQLITE_DONE {
                success = true
            }
        }
        sqlite3_finalize(userStmt)
        return success
    }
    
    // ฟังก์ชันดึงรายการ Movies สำหรับหน้า MediaListTVC
    // ถ้าส่ง storyId มาจะดึงเฉพาะหนังที่ผูกกับเรื่องนั้น ถ้าไม่ส่ง (nil) จะดึงหนังทั้งหมดเรียงตามปี
    func fetchMoviesForList(storyId: Int? = nil) -> [MediaListRow] {
        var rows: [MediaListRow] = []

        // เลือกคำสั่ง SQL ตามว่ามี storyId หรือไม่ โดยใช้ชื่อคอลัมน์ตรงกับตาราง Movies ในฐานข้อมูล
        let sql = storyId != nil
            ? "SELECT movie_id, title, release, rating, hour, cover FROM Movies WHERE story_id = ? ORDER BY release ASC, part ASC;"
            : "SELECT movie_id, title, release, rating, hour, cover FROM Movies ORDER BY release ASC, movie_id ASC;"

        var stmt: OpaquePointer?
        // เตรียมคำสั่ง SQL ก่อนรัน
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            // ผูกค่า storyId เข้ากับเครื่องหมาย ? กรณีกรองเฉพาะเรื่อง
            if let sid = storyId {
                sqlite3_bind_int(stmt, 1, Int32(sid))
            }

            // วนลูปอ่านข้อมูลทีละแถวจากผลลัพธ์ของ SQLite
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let title = String(cString: sqlite3_column_text(stmt, 1))
                let year = String(sqlite3_column_int(stmt, 2)) // release เป็น INTEGER ในตาราง Movies
                let ratingVal = sqlite3_column_double(stmt, 3)
                let hourText = String(cString: sqlite3_column_text(stmt, 4)) // hour เป็น TEXT ในตาราง Movies[cite: 6]
                let coverName = String(cString: sqlite3_column_text(stmt, 5))

                // สร้าง MediaListRow แล้วเก็บลงอาเรย์ rows เพื่อส่งให้ MediaListTVC แสดงผล
                rows.append(MediaListRow(
                    id: id,
                    title: title,
                    year: year,
                    rating: String(format: "%.1f/10", ratingVal),
                    hour: hourText.isEmpty ? "-" : hourText,
                    cover: coverName,
                    isMovie: true
                ))
            }
        }
        // ปิด statement คืนหน่วยความจำให้ SQLite
        sqlite3_finalize(stmt)
        return rows
    }
    // ฟังก์ชันดึงรายการ Books สำหรับหน้า MediaListTVC
    // ถ้าส่ง storyId มาจะดึงเฉพาะหนังสือที่ผูกกับเรื่องนั้น ถ้าไม่ส่ง (nil) จะดึงหนังสือทั้งหมดเรียงตามปี
    func fetchBooksForList(storyId: Int? = nil) -> [MediaListRow] {
        var rows: [MediaListRow] = []

        // เลือกคำสั่ง SQL ตามว่ามี storyId หรือไม่ โดยใช้ชื่อคอลัมน์ตรงกับตาราง Books ในฐานข้อมูล
        let sql = storyId != nil
            ? "SELECT book_id, title, publish, rating, page, cover FROM Books WHERE story_id = ? ORDER BY publish ASC, volume ASC;"
            : "SELECT book_id, title, publish, rating, page, cover FROM Books ORDER BY publish ASC, book_id ASC;"

        var stmt: OpaquePointer?
        // เตรียมคำสั่ง SQL ก่อนรัน
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            // ผูกค่า storyId เข้ากับเครื่องหมาย ? กรณีกรองเฉพาะเรื่อง
            if let sid = storyId {
                sqlite3_bind_int(stmt, 1, Int32(sid))
            }

            // วนลูปอ่านข้อมูลทีละแถวจากผลลัพธ์ของ SQLite
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(stmt, 0))
                let title = String(cString: sqlite3_column_text(stmt, 1))
                let year = String(sqlite3_column_int(stmt, 2)) // publish เป็น INTEGER ในตาราง Books[cite: 7]
                let ratingVal = sqlite3_column_double(stmt, 3)
                let pageText = String(cString: sqlite3_column_text(stmt, 4)) // page เป็น TEXT ในตาราง Books[cite: 7]
                let coverName = String(cString: sqlite3_column_text(stmt, 5))

                // สร้าง MediaListRow แล้วเก็บลงอาเรย์ rows เพื่อส่งให้ MediaListTVC แสดงผล
                rows.append(MediaListRow(
                    id: id,
                    title: title,
                    year: year,
                    rating: String(format: "%.1f/5", ratingVal),
                    hour: pageText.isEmpty ? "-" : pageText,
                    cover: coverName,
                    isMovie: false
                ))
            }
        }
        // ปิด statement คืนหน่วยความจำให้ SQLite
        sqlite3_finalize(stmt)
        return rows
    }
}

extension DatabaseManager {

    // ดึงรายละเอียดหนังตาม movieId เพื่อส่งให้ DetailVC
    func fetchMovieDetail(movieId: Int) -> MovieDetailData? {
        let sql = """
        SELECT movie_id, story_id, serie, title, release, rating, hour,
               age, genre, synopsis, platform, writer, director, director_wiki,
               cover, video
        FROM Movies
        WHERE movie_id = ?
        LIMIT 1;
        """

        var stmt: OpaquePointer?
        var result: MovieDetailData?

        // เตรียมคำสั่ง SQL ก่อนรัน
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(movieId))

            if sqlite3_step(stmt) == SQLITE_ROW {
                result = MovieDetailData(
                    movieId: Int(sqlite3_column_int(stmt, 0)),
                    storyId: Int(sqlite3_column_int(stmt, 1)),
                    serie: String(cString: sqlite3_column_text(stmt, 2)),
                    title: String(cString: sqlite3_column_text(stmt, 3)),
                    release: Int(sqlite3_column_int(stmt, 4)),
                    rating: sqlite3_column_double(stmt, 5),
                    hour: String(cString: sqlite3_column_text(stmt, 6)),
                    age: String(cString: sqlite3_column_text(stmt, 7)),
                    genre: String(cString: sqlite3_column_text(stmt, 8)),
                    synopsis: String(cString: sqlite3_column_text(stmt, 9)),
                    platform: String(cString: sqlite3_column_text(stmt, 10)),
                    writer: String(cString: sqlite3_column_text(stmt, 11)),
                    director: String(cString: sqlite3_column_text(stmt, 12)),
                    directorWiki: String(cString: sqlite3_column_text(stmt, 13)),
                    cover: String(cString: sqlite3_column_text(stmt, 14)),
                    video: String(cString: sqlite3_column_text(stmt, 15))
                )
            }
        }

        sqlite3_finalize(stmt)
        return result
    }

    // ดึงรายละเอียดหนังสือตาม bookId เพื่อส่งให้ DetailVC
    func fetchBookDetail(bookId: Int) -> BookDetailData? {
        let sql = """
        SELECT book_id, story_id, serie, title, publish, rating, page,
               age, genre, synopsis, publisher, writer, writer_wiki, cover
        FROM Books
        WHERE book_id = ?
        LIMIT 1;
        """

        var stmt: OpaquePointer?
        var result: BookDetailData?

        // เตรียมคำสั่ง SQL ก่อนรัน
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(bookId))

            if sqlite3_step(stmt) == SQLITE_ROW {
                result = BookDetailData(
                    bookId: Int(sqlite3_column_int(stmt, 0)),
                    storyId: Int(sqlite3_column_int(stmt, 1)),
                    serie: String(cString: sqlite3_column_text(stmt, 2)),
                    title: String(cString: sqlite3_column_text(stmt, 3)),
                    publish: Int(sqlite3_column_int(stmt, 4)),
                    rating: sqlite3_column_double(stmt, 5),
                    page: String(cString: sqlite3_column_text(stmt, 6)),
                    age: String(cString: sqlite3_column_text(stmt, 7)),
                    genre: String(cString: sqlite3_column_text(stmt, 8)),
                    synopsis: String(cString: sqlite3_column_text(stmt, 9)),
                    publisher: String(cString: sqlite3_column_text(stmt, 10)),
                    writer: String(cString: sqlite3_column_text(stmt, 11)),
                    writerWiki: String(cString: sqlite3_column_text(stmt, 12)),
                    cover: String(cString: sqlite3_column_text(stmt, 13))
                )
            }
        }

        sqlite3_finalize(stmt)
        return result
    }
}

extension DatabaseManager {

    // 1. ดึงรายการหมวด All (1 เรื่อง/ซีรีส์ แสดงภาคแรก)
    func fetchExploreAll(keyword: String = "") -> [ExploreItemData] {
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasKeyword = !trimmed.isEmpty

        let sql = hasKeyword
            ? """
              SELECT movie_id, story_id, serie, cover
              FROM Movies
              WHERE cover LIKE '%\\_1\\_%' ESCAPE '\\'
                AND (serie LIKE ? OR title LIKE ?)
              ORDER BY serie ASC;
              """
            : """
              SELECT movie_id, story_id, serie, cover
              FROM Movies
              WHERE cover LIKE '%\\_1\\_%' ESCAPE '\\'
              ORDER BY serie ASC;
              """

        var stmt: OpaquePointer?
        var items: [ExploreItemData] = []

        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            if hasKeyword {
                let pattern = "%\(trimmed)%"
                sqlite3_bind_text(stmt, 1, (pattern as NSString).utf8String, -1, nil)
                sqlite3_bind_text(stmt, 2, (pattern as NSString).utf8String, -1, nil)
            }

            while sqlite3_step(stmt) == SQLITE_ROW {
                let movieId = Int(sqlite3_column_int(stmt, 0))
                let storyId = Int(sqlite3_column_int(stmt, 1))
                let serie = String(cString: sqlite3_column_text(stmt, 2))
                let cover = String(cString: sqlite3_column_text(stmt, 3))

                items.append(ExploreItemData(
                    id: movieId,
                    storyId: storyId,
                    title: serie,
                    cover: cover,
                    isMovie: true
                ))
            }
        }

        sqlite3_finalize(stmt)
        return items
    }

    // 2. ดึงรายการหมวด Movie ทั้งหมด
    func fetchExploreMovies(keyword: String = "") -> [ExploreItemData] {
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasKeyword = !trimmed.isEmpty

        let sql = hasKeyword
            ? """
              SELECT movie_id, story_id, title, cover
              FROM Movies
              WHERE title LIKE ? OR serie LIKE ?
              ORDER BY title ASC;
              """
            : """
              SELECT movie_id, story_id, title, cover
              FROM Movies
              ORDER BY title ASC;
              """

        var stmt: OpaquePointer?
        var items: [ExploreItemData] = []

        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            if hasKeyword {
                let pattern = "%\(trimmed)%"
                sqlite3_bind_text(stmt, 1, (pattern as NSString).utf8String, -1, nil)
                sqlite3_bind_text(stmt, 2, (pattern as NSString).utf8String, -1, nil)
            }

            while sqlite3_step(stmt) == SQLITE_ROW {
                let movieId = Int(sqlite3_column_int(stmt, 0))
                let storyId = Int(sqlite3_column_int(stmt, 1))
                let title = String(cString: sqlite3_column_text(stmt, 2))
                let cover = String(cString: sqlite3_column_text(stmt, 3))

                items.append(ExploreItemData(
                    id: movieId,
                    storyId: storyId,
                    title: title,
                    cover: cover,
                    isMovie: true
                ))
            }
        }

        sqlite3_finalize(stmt)
        return items
    }

    // 3. ดึงรายการหมวด Book ทั้งหมด
    func fetchExploreBooks(keyword: String = "") -> [ExploreItemData] {
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasKeyword = !trimmed.isEmpty

        let sql = hasKeyword
            ? """
              SELECT book_id, story_id, title, cover
              FROM Books
              WHERE title LIKE ? OR serie LIKE ?
              ORDER BY title ASC;
              """
            : """
              SELECT book_id, story_id, title, cover
              FROM Books
              ORDER BY title ASC;
              """

        var stmt: OpaquePointer?
        var items: [ExploreItemData] = []

        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            if hasKeyword {
                let pattern = "%\(trimmed)%"
                sqlite3_bind_text(stmt, 1, (pattern as NSString).utf8String, -1, nil)
                sqlite3_bind_text(stmt, 2, (pattern as NSString).utf8String, -1, nil)
            }

            while sqlite3_step(stmt) == SQLITE_ROW {
                let bookId = Int(sqlite3_column_int(stmt, 0))
                let storyId = Int(sqlite3_column_int(stmt, 1))
                let title = String(cString: sqlite3_column_text(stmt, 2))
                let cover = String(cString: sqlite3_column_text(stmt, 3))

                items.append(ExploreItemData(
                    id: bookId,
                    storyId: storyId,
                    title: title,
                    cover: cover,
                    isMovie: false
                ))
            }
        }

        sqlite3_finalize(stmt)
        return items
    }
}

extension DatabaseManager {

    // ดึงรายการที่ผู้ใช้กด Favorite/Bookmark ไว้ (filterType: "all", "movie", "book")
    func fetchBookmarks(userId: Int, filterType: String = "all") -> [BookmarkItemData] {
        var rows: [BookmarkItemData] = []
        let normalizedFilter = filterType.lowercased()

        let sql: String
        switch normalizedFilter {
        case "movie":
            sql = """
            SELECT m.movie_id, m.story_id, m.title, m.cover, 'movie' AS type
            FROM Favorites f
            JOIN Movies m ON f.item_id = m.movie_id AND f.type = 'movie'
            WHERE f.user_id = ?
            ORDER BY f.rowid DESC;
            """
        case "book":
            sql = """
            SELECT b.book_id, b.story_id, b.title, b.cover, 'book' AS type
            FROM Favorites f
            JOIN Books b ON f.item_id = b.book_id AND f.type = 'book'
            WHERE f.user_id = ?
            ORDER BY f.rowid DESC;
            """
        default:
            sql = """
            SELECT item_id, story_id, title, cover, type
            FROM (
                SELECT m.movie_id AS item_id, m.story_id, m.title, m.cover, 'movie' AS type, f.rowid AS fav_order
                FROM Favorites f
                JOIN Movies m ON f.item_id = m.movie_id AND f.type = 'movie'
                WHERE f.user_id = ?
                UNION ALL
                SELECT b.book_id AS item_id, b.story_id, b.title, b.cover, 'book' AS type, f.rowid AS fav_order
                FROM Favorites f
                JOIN Books b ON f.item_id = b.book_id AND f.type = 'book'
                WHERE f.user_id = ?
            )
            ORDER BY fav_order DESC;
            """
        }

        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(userId))
            if normalizedFilter != "movie" && normalizedFilter != "book" {
                sqlite3_bind_int(stmt, 2, Int32(userId))
            }

            while sqlite3_step(stmt) == SQLITE_ROW {
                let itemId = Int(sqlite3_column_int(stmt, 0))
                let storyId = Int(sqlite3_column_int(stmt, 1))
                let title = readText(stmt, 2)
                let cover = readText(stmt, 3)
                let typeText = readText(stmt, 4)

                rows.append(BookmarkItemData(
                    itemId: itemId,
                    storyId: storyId,
                    title: title,
                    cover: cover,
                    isMovie: (typeText == "movie")
                ))
            }
        }

        sqlite3_finalize(stmt)
        return rows
    }
    
    // ดึงเรื่องย่อเฉพาะภาค 1 หรือเล่ม 1 ตามประเภทสื่อที่เลือก
    func getSynopsisByStoryId(storyId: Int, mediaType: String) -> String {
        var sql = ""
        
        if mediaType.lowercased() == "movie" {
            // ถ้าเป็นหมวดหนัง ให้ดึง synopsis ของหนังเรื่องนั้นที่ part = 1
            sql = "SELECT synopsis FROM Movies WHERE story_id = ? AND part = 1 LIMIT 1;"
        } else {
            // ถ้าเป็นหมวดหนังสือ ให้ดึง synopsis ของหนังสือเรื่องนั้นที่ volume = 1
            sql = "SELECT synopsis FROM Books WHERE story_id = ? AND volume = 1 LIMIT 1;"
        }
        
        var stmt: OpaquePointer?
        var synopsis = ""
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(storyId))
            if sqlite3_step(stmt) == SQLITE_ROW, let cStr = sqlite3_column_text(stmt, 0) {
                synopsis = String(cString: cStr)
            }
        }
        sqlite3_finalize(stmt)
        return synopsis
    }
    
    // ดึงชื่อ serie จาก story_id
    func getSerieByStoryId(storyId: Int) -> String {
        let sql = "SELECT serie FROM Movies WHERE story_id = ? LIMIT 1;"
        var stmt: OpaquePointer?
        var serieName = ""
        
        if sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_int(stmt, 1, Int32(storyId))
            if sqlite3_step(stmt) == SQLITE_ROW {
                serieName = readText(stmt, 0)
            }
        }
        sqlite3_finalize(stmt)
        return serieName
    }
}
