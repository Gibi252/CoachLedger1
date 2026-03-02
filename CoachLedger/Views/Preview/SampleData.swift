//
//  SampleData.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import Foundation
import SwiftData

enum SampleData {
    static func makeContainer() -> ModelContainer {
        let schema = Schema([Student.self, Lesson.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])

        let context = ModelContext(container)

        let s1 = Student(fullName: "Иван Петров", phoneOrNote: "WhatsApp", lessonsBalance: 5, colorTag: "blue")
        let s2 = Student(fullName: "Анна Смирнова", phoneOrNote: "Только Telegram", lessonsBalance: 0, colorTag: "pink")
        context.insert(s1)
        context.insert(s2)

        let l1 = Lesson(studentId: s1.id, startDate: Date().addingTimeInterval(60*60), durationMinutes: 45)
        let l2 = Lesson(studentId: s2.id, startDate: Date().addingTimeInterval(2*60*60), durationMinutes: 45, status: .scheduled)
        context.insert(l1)
        context.insert(l2)

        try? context.save()
        return container
    }
}
