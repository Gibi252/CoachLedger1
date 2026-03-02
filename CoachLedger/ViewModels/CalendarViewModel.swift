//
//  CalendarViewModel.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//
import Foundation
import Combine
import SwiftData

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date = Date()

    func dayBounds(for date: Date) -> (start: Date, end: Date) {
        let start = Calendar.current.startOfDay(for: date)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        return (start, end)
    }

    func shiftDay(_ delta: Int) {
        if let newDate = Calendar.current.date(byAdding: .day, value: delta, to: selectedDate) {
            selectedDate = newDate
        }
    }
}
