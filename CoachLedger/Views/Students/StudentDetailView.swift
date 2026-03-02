//
//  StudentDetailView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct StudentDetailView: View {
    @Environment(\.modelContext) private var context
    let studentId: UUID

    @State private var filter: HistoryFilter = .all

    enum HistoryFilter: String, CaseIterable, Identifiable {
        case all = "Все"
        case completed = "Завершённые"
        case canceled = "Отменённые"
        var id: String { rawValue }
    }

    var body: some View {
        if let student = fetchStudent() {
            List {
                Section {
                    HStack {
                        Text(student.fullName).font(.headline)
                        Spacer()
                        Text("Баланс: \(student.lessonsBalance)").foregroundStyle(.secondary)
                    }

                    if let note = student.phoneOrNote, !note.isEmpty {
                        Text(note).font(.caption).foregroundStyle(.secondary)
                    }

                    HStack {
                        Button("−1") { adjustBalance(student, delta: -1) }
                        Spacer()
                        Button("+1") { adjustBalance(student, delta: +1) }
                    }
                }

                Section {
                    Picker("Фильтр", selection: $filter) {
                        ForEach(HistoryFilter.allCases) { f in
                            Text(f.rawValue).tag(f)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("История уроков") {
                    ForEach(filteredLessons()) { lesson in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(dateTime(lesson.startDate)).font(.subheadline)
                            Text("Статус: \(lesson.status.titleRU)")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }

                    if filteredLessons().isEmpty {
                        Text("Пока нет уроков").foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Карточка")
        } else {
            ContentUnavailableView("Ученик не найден", systemImage: "person.crop.circle.badge.questionmark")
        }
    }

    private func fetchStudent() -> Student? {
        let d = FetchDescriptor<Student>(predicate: #Predicate { $0.id == studentId })
        return (try? context.fetch(d))?.first
    }

    private func adjustBalance(_ student: Student, delta: Int) {
        student.lessonsBalance = max(0, student.lessonsBalance + delta)
        try? context.save()
    }

    private func lessonsForStudent() -> [Lesson] {
        let d = FetchDescriptor<Lesson>(
            predicate: #Predicate { $0.studentId == studentId },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return (try? context.fetch(d)) ?? []
    }

    private func filteredLessons() -> [Lesson] {
        let all = lessonsForStudent()
        switch filter {
        case .all:
            return all
        case .completed:
            return all.filter { $0.status == .completed_success }
        case .canceled:
            return all.filter { $0.status == .canceled_student_fault || $0.status == .canceled_teacher_fault }
        }
    }

    private func dateTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }
}
