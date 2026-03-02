//
//  LessonCreateView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct LessonCreateView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let defaultDurationMinutes: Int
    let notificationsEnabled: Bool

    @State private var selectedStudentId: UUID? = nil
    @State private var startDate: Date = Date()
    @State private var durationMinutes: Int
    @State private var notes: String = ""
    @State private var recurrence: LessonRecurrence = .none
    @State private var recurrenceUntil: Date? = nil

    init(defaultDurationMinutes: Int, notificationsEnabled: Bool) {
        self.defaultDurationMinutes = defaultDurationMinutes
        self.notificationsEnabled = notificationsEnabled
        _durationMinutes = State(initialValue: defaultDurationMinutes)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Ученик") {
                    Picker("Выберите ученика", selection: Binding(
                        get: { selectedStudentId ?? UUID() },
                        set: { selectedStudentId = $0 }
                    )) {
                        ForEach(activeStudents(), id: \.id) { s in
                            Text(s.fullName).tag(s.id)
                        }
                    }
                }

                Section("Дата и время") {
                    DatePicker("Начало", selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                    Stepper("Длительность: \(durationMinutes) мин", value: $durationMinutes, in: 15...180, step: 5)
                }

                Section("Повторение") {
                    Picker("Повторять", selection: $recurrence) {
                        ForEach(LessonRecurrence.allCases) { r in
                            Text(r.titleRU).tag(r)
                        }
                    }
                    .pickerStyle(.menu)

                    if recurrence != .none {
                        Toggle(isOn: Binding(
                            get: { recurrenceUntil != nil },
                            set: { newValue in recurrenceUntil = newValue ? Calendar.current.date(byAdding: .month, value: 3, to: startDate) : nil }
                        )) {
                            Text("Закончить повторение")
                        }

                        if let until = recurrenceUntil {
                            DatePicker("До даты", selection: Binding(get: { until }, set: { recurrenceUntil = $0 }), displayedComponents: [.date])
                        }
                    }
                }

                Section("Заметки") {
                    TextField("Опционально", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("Новый урок")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Сохранить") { save() }
                        .disabled(selectedStudentId == nil || activeStudents().isEmpty)
                }
            }
        }
        .onAppear {
            if selectedStudentId == nil {
                selectedStudentId = activeStudents().first?.id
            }
        }
    }

    private func activeStudents() -> [Student] {
        let d = FetchDescriptor<Student>(predicate: #Predicate { $0.isActive == true },
                                        sortBy: [SortDescriptor(\.fullName, order: .forward)])
        return (try? context.fetch(d)) ?? []
    }

    private func save() {
        guard let sid = selectedStudentId else { return }

        let lesson = Lesson(
            studentId: sid,
            startDate: startDate,
            durationMinutes: durationMinutes,
            status: .scheduled,
            notes: notes.isEmpty ? nil : notes,
            recurrence: recurrence,
            recurrenceUntil: recurrenceUntil
        )
        context.insert(lesson)
        try? context.save()

        let fireDate = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: startDate) ?? startDate.addingTimeInterval(TimeInterval(durationMinutes * 60))
        NotificationManager.shared.scheduleLessonOutcomeNotification(
            lessonId: lesson.id,
            fireDate: fireDate,
            notificationId: lesson.notificationId,
            notificationsEnabled: notificationsEnabled
        )

        dismiss()
    }
}

