//
//  Todo.swift
//  WidgetKitExemple
//
//  Created by Madalin Zaharia on 01.11.2025.
//


import Foundation

struct Todo: Decodable, Identifiable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
}