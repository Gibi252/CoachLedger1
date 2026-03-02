//
//  RescheduleView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct RescheduleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = true

    let lessonId: UUID
    @State private var newStartDate: Date = Date()

    var body: some View {
        NavigationStack {
            if let lesson = fetchLesson() {
                Form {
                    Section("Перенос") {
                        DatePicker("Новая дата/время", selection: $newStartDate, displayedComponents: [.date, .hourAndMinute])
                        Text("Длительность: \(lesson.durationMinutes) мин")
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Перенести урок")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Отмена") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Сохранить") { save(lesson) }
                    }
                }
                .onAppear { newStartDate = lesson.startDate }
            } else {
                ContentUnavailableView("Урок не найден", systemImage: "calendar.badge.exclamationmark")
            }
        }
    }

    private func save(_ lesson: Lesson) {
        // отменяем старое уведомление
        NotificationManager.shared.cancelNotification(notificationId: lesson.notificationId)

        lesson.startDate = newStartDate
        lesson.status = .rescheduled
        lesson.updatedAt = Date()
        // новый notificationId чтобы точно не конфликтовать
        lesson.notificationId = UUID().uuidString

        try? context.save()

        let fireDate = Calendar.current.date(byAdding: .minute, value: lesson.durationMinutes, to: lesson.startDate) ?? lesson.startDate.addingTimeInterval(TimeInterval(lesson.durationMinutes * 60))
        NotificationManager.shared.scheduleLessonOutcomeNotification(
            lessonId: lesson.id,
            fireDate: fireDate,
            notificationId: lesson.notificationId,
            notificationsEnabled: notificationsEnabled
        )

        dismiss()
    }

    private func fetchLesson() -> Lesson? {
        let d = FetchDescriptor<Lesson>(predicate: #Predicate { $0.id == lessonId })
        return (try? context.fetch(d))?.first
    }
}
