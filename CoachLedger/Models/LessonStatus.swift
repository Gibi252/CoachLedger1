//
//  LessonStatus.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation

enum LessonStatus: String, Codable, CaseIterable, Identifiable {
    case scheduled
    case completed_success
    case canceled_student_fault
    case canceled_teacher_fault
    case rescheduled
    case stopped

    var id: String { rawValue }

    var titleRU: String {
        switch self {
        case .scheduled: return "Запланирован"
        case .completed_success: return "Успешно"
        case .canceled_student_fault: return "Отменён (вина ученика)"
        case .canceled_teacher_fault: return "Отменён (вина учителя)"
        case .rescheduled: return "Перенесён"
        case .stopped: return "Перестал заниматься"
        }
    }

    var needsDeductLesson: Bool {
        switch self {
        case .completed_success, .canceled_student_fault: return true
        default: return false
        }
    }
}
