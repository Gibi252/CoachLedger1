//
//  AppRouter.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import Foundation
import Combine
@MainActor
final class AppRouter: ObservableObject {
    @Published var outcomeLessonId: UUID? = nil
    @Published var rescheduleLessonId: UUID? = nil

    func openOutcome(lessonId: UUID) {
        outcomeLessonId = lessonId
    }

    func openReschedule(lessonId: UUID) {
        rescheduleLessonId = lessonId
    }

    func reset() {
        outcomeLessonId = nil
        rescheduleLessonId = nil
    }
}
