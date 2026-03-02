//
//  Lesson.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftData

enum LessonRecurrence: String, Codable, CaseIterable, Identifiable {
    case none
    case daily
    case weekly
    case yearly

    var id: String { rawValue }

    var titleRU: String {
        switch self {
        case .none: return "Не повторять"
        case .daily: return "Каждый день"
        case .weekly: return "Каждую неделю"
        case .yearly: return "Каждый год"
        }
    }
}

@Model
final class Lesson {
    @Attribute(.unique) var id: UUID
    var studentId: UUID
    var startDate: Date
    var durationMinutes: Int
    var statusRaw: String
    var createdAt: Date
    var updatedAt: Date
    var notes: String?
    var notificationId: String

    // Recurrence
    var recurrenceRaw: String
    var recurrenceUntil: Date?

    var status: LessonStatus {
        get { LessonStatus(rawValue: statusRaw) ?? .scheduled }
        set { statusRaw = newValue.rawValue }
    }

    var recurrence: LessonRecurrence {
        get { LessonRecurrence(rawValue: recurrenceRaw) ?? .none }
        set { recurrenceRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        studentId: UUID,
        startDate: Date,
        durationMinutes: Int = 45,
        status: LessonStatus = .scheduled,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        notes: String? = nil,
        notificationId: String = UUID().uuidString,
        recurrence: LessonRecurrence = .none,
        recurrenceUntil: Date? = nil
    ) {
        self.id = id
        self.studentId = studentId
        self.startDate = startDate
        self.durationMinutes = durationMinutes
        self.statusRaw = status.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.notes = notes
        self.notificationId = notificationId
        self.recurrenceRaw = recurrence.rawValue
        self.recurrenceUntil = recurrenceUntil
    }
}
