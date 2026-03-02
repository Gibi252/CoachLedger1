//
//  AppDelegate.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import UIKit
import UserNotifications
import SwiftData

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    // Слабая ссылка на router задаётся из App
    weak var router: AppRouter?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        NotificationManager.shared.registerCategories()
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        defer { completionHandler() }

        let userInfo = response.notification.request.content.userInfo
        guard let lessonIdStr = userInfo["lessonId"] as? String,
              let lessonId = UUID(uuidString: lessonIdStr) else { return }

        let actionId = response.actionIdentifier
        // DEFAULT_ACTION_IDENTIFIER = тап по уведомлению (без quick action)
        if actionId == UNNotificationDefaultActionIdentifier {
            Task { @MainActor in
                router?.openOutcome(lessonId: lessonId)
            }
            return
        }

        // Quick actions
        Task { @MainActor in
            await handleQuickAction(actionIdentifier: actionId, lessonId: lessonId)
        }
    }

    @MainActor
    private func handleQuickAction(actionIdentifier: String, lessonId: UUID) async {
        let context = ModelContext(Persistence.container)

        guard let lesson = fetchLesson(id: lessonId, context: context) else { return }
        guard let student = fetchStudent(id: lesson.studentId, context: context) else { return }

        let now = Date()
        lesson.updatedAt = now

        func save() {
            try? context.save()
        }

        switch actionIdentifier {
        case NotificationAction.success.rawValue:
            apply(status: .completed_success, lesson: lesson, student: student, context: context)
            save()

        case NotificationAction.cancelStudent.rawValue:
            apply(status: .canceled_student_fault, lesson: lesson, student: student, context: context)
            save()

        case NotificationAction.cancelTeacher.rawValue:
            lesson.status = .canceled_teacher_fault
            save()

        case NotificationAction.reschedule.rawValue:
            // Нужен UI — открываем экран переноса
            router?.openReschedule(lessonId: lessonId)

        case NotificationAction.stopped.rawValue:
            router?.openOutcome(lessonId: lessonId) // там будет confirm + “перестал заниматься”
        default:
            break
        }
    }

    @MainActor
    private func apply(status: LessonStatus, lesson: Lesson, student: Student, context: ModelContext) {
        lesson.status = status

        // Для quick action без UI: если баланс 0 — "не списывать" по умолчанию (лучший safe UX)
        let result = LessonStatusHandler.applyStatus(
            currentBalance: student.lessonsBalance,
            status: status,
            balanceWhenZeroDecision: .dontDeduct
        )
        student.lessonsBalance = result.newBalance
    }

    private func fetchLesson(id: UUID, context: ModelContext) -> Lesson? {
        let descriptor = FetchDescriptor<Lesson>(predicate: #Predicate { $0.id == id })
        return (try? context.fetch(descriptor))?.first
    }

    private func fetchStudent(id: UUID, context: ModelContext) -> Student? {
        let descriptor = FetchDescriptor<Student>(predicate: #Predicate { $0.id == id })
        return (try? context.fetch(descriptor))?.first
    }
}
