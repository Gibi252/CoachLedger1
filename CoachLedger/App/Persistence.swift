//
//  Persistence.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftData

enum Persistence {
    static let container: ModelContainer = {
        do {
            let schema = Schema([Student.self, Lesson.self])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Не удалось создать ModelContainer: \(error)")
        }
    }()
}
