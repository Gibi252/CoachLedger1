//
//  Student.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftData

@Model
final class Student {
    @Attribute(.unique) var id: UUID
    var fullName: String
    var phoneOrNote: String?
    var lessonsBalance: Int
    var isActive: Bool
    var colorTag: String?

    init(
        id: UUID = UUID(),
        fullName: String,
        phoneOrNote: String? = nil,
        lessonsBalance: Int,
        isActive: Bool = true,
        colorTag: String? = nil
    ) {
        self.id = id
        self.fullName = fullName
        self.phoneOrNote = phoneOrNote
        self.lessonsBalance = max(0, lessonsBalance)
        self.isActive = isActive
        self.colorTag = colorTag
    }
}
