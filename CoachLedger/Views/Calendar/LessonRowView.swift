//
//  LessonRowView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct LessonRowView: View {
    @Environment(\.modelContext) private var context
    let lesson: Lesson

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(timeTitle(lesson.startDate))
                    .font(.headline)

                Text(studentName(lesson.studentId))
                    .font(.subheadline)

                Text("Статус: \(lesson.status.titleRU)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("Баланс: \(studentBalance(lesson.studentId))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }

    private func studentName(_ id: UUID) -> String {
        let d = FetchDescriptor<Student>(predicate: #Predicate { $0.id == id })
        return (try? context.fetch(d))?.first?.fullName ?? "—"
    }

    private func studentBalance(_ id: UUID) -> String {
        let d = FetchDescriptor<Student>(predicate: #Predicate { $0.id == id })
        return String((try? context.fetch(d))?.first?.lessonsBalance ?? 0)
    }

    private func timeTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.timeStyle = .short
        f.dateStyle = .none
        return f.string(from: date)
    }
}
