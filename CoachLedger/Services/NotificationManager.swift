//
//  NotificationManager.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import UserNotifications

enum NotificationAction: String {
    case success = "ACTION_SUCCESS"
    case cancelStudent = "ACTION_CANCEL_STUDENT"
    case cancelTeacher = "ACTION_CANCEL_TEACHER"
    case reschedule = "ACTION_RESCHEDULE"
    case stopped = "ACTION_STOPPED"
}

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    static let lessonCategoryId = "LESSON_OUTCOME_CATEGORY"

    func registerCategories() {
        let success = UNNotificationAction(identifier: NotificationAction.success.rawValue, title: "успешно", options: [])
        let cancelStudent = UNNotificationAction(identifier: NotificationAction.cancelStudent.rawValue, title: "отменен (ученик)", options: [])
        let cancelTeacher = UNNotificationAction(identifier: NotificationAction.cancelTeacher.rawValue, title: "отменен (учитель)", options: [])
        let reschedule = UNNotificationAction(identifier: NotificationAction.reschedule.rawValue, title: "перенесен", options: [.foreground])
        let stopped = UNNotificationAction(identifier: NotificationAction.stopped.rawValue, title: "перестал заниматься", options: [.foreground, .destructive])

        let category = UNNotificationCategory(
            identifier: Self.lessonCategoryId,
            actions: [success, cancelStudent, cancelTeacher, reschedule, stopped],
            intentIdentifiers: [],
            options: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    func requestAuthorizationIfNeeded(completion: @escaping (Bool) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                completion(true)
            case .denied:
                completion(false)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    completion(granted)
                }
            @unknown default:
                completion(false)
            }
        }
    }

    // ADD: schedule notification for lesson outcome
    func scheduleLessonOutcomeNotification(
        lessonId: UUID,
        fireDate: Date,
        notificationId: String,
        notificationsEnabled: Bool
    ) {
        guard notificationsEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Как прошел ваш урок?"
        content.body = "Откройте, чтобы выбрать статус."
        content.sound = .default
        content.categoryIdentifier = NotificationManager.lessonCategoryId
        content.userInfo = ["lessonId": lessonId.uuidString]

        let triggerDate = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

        let request = UNNotificationRequest(identifier: notificationId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    // ADD: cancel pending notification by id
    func cancelNotification(notificationId: String) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [notificationId])
    }

    // Optional alias to support both call styles
    func cancelNotification(_ notificationId: String) {
        cancelNotification(notificationId: notificationId)
    }
}
