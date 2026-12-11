//
//  Task.swift
//  LoginApp
//
//  Created by Turno Mananas on 09/12/2026.
//
import FirebaseFirestore

struct ToDo: Codable {
    var id: String
    var title: String
    var done: Bool
    let userId: String
}
