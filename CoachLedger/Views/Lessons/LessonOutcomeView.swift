//
//  LessonOutcomeView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct LessonOutcomeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = true

    let lessonId: UUID

    @State private var showZeroAlert = false
    @State private var pendingStatus: LessonStatus? = nil
    @State private var showStoppedConfirm = false
    @State private var toast: String? = nil
    @State private var showToast = false

    var body: some View {
        NavigationStack {
            if let lesson = fetchLesson(), let student = fetchStudent(lesson.studentId) {
                Form {
                    Section("Урок") {
                        Text("Ученик: \(student.fullName)")
                        Text("Время: \(dateTime(lesson.startDate))")
                        Text("Баланс: \(student.lessonsBalance)")
                            .foregroundStyle(.secondary)
                    }

                    Section("Выберите статус") {
                        statusButton("успешно", .completed_success, lesson: lesson, student: student)
                        statusButton("отменен по вине ученика", .canceled_student_fault, lesson: lesson, student: student)
                        statusButton("отменен по вине учителя", .canceled_teacher_fault, lesson: lesson, student: student)
                        Button("перенесен") {
                            lesson.status = .rescheduled
                            try? context.save()
                            dismiss()
                            // Откроется из календаря/нотификации; для MVP — просто закрываем
                        }
                        Button("перестал заниматься") {
                            showStoppedConfirm = true
                        }
                        .foregroundStyle(.red)
                    }
                }
                .navigationTitle("Итог урока")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Готово") { dismiss() }
                    }
                }
                .alert("Баланс 0", isPresented: $showZeroAlert) {
                    Button("Не списывать") {
                        if let st = pendingStatus {
                            applyStatus(st, zeroDecision: .dontDeduct, lesson: lesson, student: student)
                        }
                    }
                    Button("Списать (в минус нельзя)") {
                        if let st = pendingStatus {
                            applyStatus(st, zeroDecision: .deductKeepZero, lesson: lesson, student: student)
                        }
                    }
                    Button("Отмена", role: .cancel) { pendingStatus = nil }
                } message: {
                    Text("Списать урок всё равно?")
                }
                .alert("Подтвердите", isPresented: $showStoppedConfirm) {
                    Button("Перестал заниматься", role: .destructive) {
                        stopStudentFlow(lesson: lesson, student: student)
                    }
                    Button("Отмена", role: .cancel) {}
                } message: {
                    Text("Ученик станет неактивным, будущие уроки будут скрыты, уведомления отменены.")
                }
                .overlay(alignment: .top) {
                    if showToast, let toast {
                        Text(toast)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.top, 12)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
            } else {
                ContentUnavailableView("Урок не найден", systemImage: "calendar.badge.exclamationmark")
            }
        }
    }

    private func statusButton(_ title: String, _ status: LessonStatus, lesson: Lesson, student: Student) -> some View {
        Button(title) {
            if status.needsDeductLesson && student.lessonsBalance == 0 {
                pendingStatus = status
                showZeroAlert = true
            } else {
                applyStatus(status, zeroDecision: .dontDeduct, lesson: lesson, student: student)
            }
        }
    }

    private func applyStatus(_ status: LessonStatus, zeroDecision: DeductDecision, lesson: Lesson, student: Student) {
        lesson.status = status
        lesson.updatedAt = Date()

        let result = LessonStatusHandler.applyStatus(
            currentBalance: student.lessonsBalance,
            status: status,
            balanceWhenZeroDecision: zeroDecision
        )
        student.lessonsBalance = result.newBalance

        try? context.save()

        if let msg = result.toastMessage {
            toast = msg
            withAnimation { showToast = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation { showToast = false }
            }
        }
    }

    private func stopStudentFlow(lesson: Lesson, student: Student) {
        lesson.status = .stopped
        student.isActive = false

        // Скрываем будущие уроки: помечаем canceled_teacher_fault (мягко), чтобы история не пропала
        // Скрываем будущие уроки: помечаем canceled_teacher_fault (мягко), чтобы история не пропала
        let now = Date()
        let studentId = student.id
        // Use captured values in the predicate to avoid mixing key paths and model references
        let d = FetchDescriptor<Lesson>(predicate: #Predicate { lesson in
            lesson.studentId == studentId && lesson.startDate > now
        })
        let future = (try? context.fetch(d)) ?? []

        for l in future {
            NotificationManager.shared.cancelNotification(notificationId: l.notificationId)
            l.status = .canceled_teacher_fault
            l.updatedAt = Date()
        }

        try? context.save()
    }

    private func fetchLesson() -> Lesson? {
        let d = FetchDescriptor<Lesson>(predicate: #Predicate { $0.id == lessonId })
        return (try? context.fetch(d))?.first
    }

    private func fetchStudent(_ id: UUID) -> Student? {
        let d = FetchDescriptor<Student>(predicate: #Predicate { $0.id == id })
        return (try? context.fetch(d))?.first
    }

    private func dateTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }
}

