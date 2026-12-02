//
//  Models.swift
//  Based on Book
//
//  Created by Onpreeya Arab on 30/11/2569 BE.
//

import Foundation

// 1. ตาราง Movies
struct Movies {
    let movieId: Int
    let storyId: Int
    let serie: String
    let title: String
    let part: Int
    let release: Int
    let rating: Double
    let hour: String
    let age: String
    let genre: String
    let synopsis: String
    let platform: String
    let writer: String
    let director: String
    let directorWiki: String
    let cover: String
    let video: String
}

// 2. ตาราง Books
struct Books {
    let bookId: Int
    let storyId: Int
    let serie: String
    let title: String
    let volume: Int
    let publish: Int
    let rating: Double
    let page: String
    let age: String
    let genre: String
    let synopsis: String
    let publisher: String
    let writer: String
    let writerWiki: String
    let cover: String
}

// 3. ตาราง Users
struct Users {
    let userId: Int
    let username: String
    let password: String
}

// 4. ตาราง Favorites
struct Favorites {
    let userId: Int
    let itemId: Int
    let type: String // เก็บค่า "movie" หรือ "book"
}

// 5. for you
struct forYouItems {
    let itemId: Int
    let storyId: Int
    let type: String   // "movie" หรือ "book"
    let title: String
    let cover: String
    let rating: Double
}

struct MediaListRow {
    let id: Int
    let title: String
    let year: String
    let rating: String
    let hour: String
    let cover: String
    let isMovie: Bool
}
