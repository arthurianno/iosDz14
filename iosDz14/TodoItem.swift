//
//  TodoItem.swift
//  iosDz14
//
//  Created by Артур on 09.06.2026.
//

import Foundation

struct TodoItem: Codable, Identifiable, Equatable {
    let id: Int
    var title: String
    var completed: Bool
    let userId: Int
}
