//
//  CalendarDayListView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import SwiftUI
import SwiftData

enum CalendarMode: String, CaseIterable, Identifiable {
    case day
    case week
    case month

    var id: String { rawValue }

    var titleRU: String {
        switch self {
        case .day: return "День"
        case .week: return "Неделя"
        case .month: return "Месяц"
        }
    }
}

struct CalendarDayListView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var router: AppRouter

    @StateObject private var vm = CalendarViewModel()
    @State private var showCreate = false

    @AppStorage("defaultDurationMinutes") private var defaultDurationMinutes: Int = 45
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = true
    
    @State private var mode: CalendarMode = .day

    private func allLessons() -> [Lesson] {
        let d = FetchDescriptor<Lesson>(sortBy: [SortDescriptor<Lesson>(\.startDate, order: .forward)])
        return (try? context.fetch(d)) ?? []
    }

    private func makeVisibleRange() -> (start: Date, end: Date) {
        let cal = Calendar.current
        switch mode {
        case .day:
            let start = cal.startOfDay(for: vm.selectedDate)
            let end = cal.date(byAdding: .day, value: 1, to: start)!
            return (start, end)
        case .week:
            let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: vm.selectedDate))!
            let end = cal.date(byAdding: .day, value: 7, to: weekStart)!
            return (weekStart, end)
        case .month:
            let comps = cal.dateComponents([.year, .month], from: vm.selectedDate)
            let start = cal.date(from: comps)!
            let end = cal.date(byAdding: .month, value: 1, to: start)!
            return (start, end)
        }
    }

    private struct Occurrence: Identifiable {
        let id = UUID()
        let baseLesson: Lesson
        let startDate: Date
    }

    private func expandOccurrences(in range: (start: Date, end: Date), from lessons: [Lesson]) -> [Occurrence] {
        let cal = Calendar.current
        var result: [Occurrence] = []

        for l in lessons where l.status == .scheduled { // показываем только запланированные
            let until = l.recurrenceUntil ?? range.end
            let localEnd = min(until, range.end)

            func push(_ date: Date) {
                if date >= range.start && date < range.end {
                    result.append(Occurrence(baseLesson: l, startDate: date))
                }
            }

            switch l.recurrence {
            case .none:
                push(l.startDate)
            case .daily:
                var d = l.startDate
                while d < localEnd {
                    push(d)
                    guard let nd = cal.date(byAdding: .day, value: 1, to: d) else { break }
                    d = nd
                }
            case .weekly:
                var d = l.startDate
                while d < localEnd {
                    push(d)
                    guard let nd = cal.date(byAdding: .weekOfYear, value: 1, to: d) else { break }
                    d = nd
                }
            case .yearly:
                var d = l.startDate
                while d < localEnd {
                    push(d)
                    guard let nd = cal.date(byAdding: .year, value: 1, to: d) else { break }
                    d = nd
                }
            }
        }
        return result.sorted { $0.startDate < $1.startDate }
    }

    private var lessons: [Lesson] { allLessons() }
    private var visibleRange: (start: Date, end: Date) { makeVisibleRange() }
    private var occurrences: [Occurrence] { expandOccurrences(in: visibleRange, from: lessons) }

    var body: some View {
        Group {
            switch mode {
            case .day:
                List {
                    ForEach(occurrences) { o in
                        LessonRowView(lesson: o.baseLesson)
                            .contentShape(Rectangle())
                            .onTapGesture { router.openOutcome(lessonId: o.baseLesson.id) }
                    }
                    if occurrences.isEmpty {
                        ContentUnavailableView(
                            "Нет уроков",
                            systemImage: "calendar.badge.minus",
                            description: Text("Добавьте урок кнопкой +")
                        )
                    }
                }
            case .week:
                List {
                    ForEach(groupByDay(occurrences), id: \.0) { day, items in
                        Section(dateTitle(for: day)) {
                            ForEach(items) { o in
                                LessonRowView(lesson: o.baseLesson)
                                    .contentShape(Rectangle())
                                    .onTapGesture { router.openOutcome(lessonId: o.baseLesson.id) }
                            }
                        }
                    }
                }
            case .month:
                monthGrid(range: visibleRange, occurrences: occurrences)
            }
        }
        .navigationTitle(navigationTitle())
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left") }
                    Button { shift(1) } label: { Image(systemName: "chevron.right") }
                }
            }
            ToolbarItem(placement: .principal) {
                Picker("Режим", selection: $mode) {
                    ForEach(CalendarMode.allCases) { m in
                        Text(m.titleRU).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 280)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showCreate = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showCreate) {
            LessonCreateView(
                defaultDurationMinutes: defaultDurationMinutes,
                notificationsEnabled: notificationsEnabled
            )
        }
        .sheet(item: Binding(
            get: { router.outcomeLessonId.map(LessonIdBox.init) },
            set: { _ in router.outcomeLessonId = nil }
        )) { box in
            LessonOutcomeView(lessonId: box.id)
        }
        .sheet(item: Binding(
            get: { router.rescheduleLessonId.map(LessonIdBox.init) },
            set: { _ in router.rescheduleLessonId = nil }
        )) { box in
            RescheduleView(lessonId: box.id)
        }
    }

    private func dateTitle(for date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateStyle = .medium
        return f.string(from: date)
    }

    private func navigationTitle() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        switch mode {
        case .day:
            f.dateStyle = .medium
            return f.string(from: vm.selectedDate)
        case .week:
            let cal = Calendar.current
            let start = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: vm.selectedDate))!
            let end = cal.date(byAdding: .day, value: 6, to: start)!
            f.dateStyle = .medium
            return f.string(from: start) + " – " + f.string(from: end)
        case .month:
            let f2 = DateFormatter()
            f2.locale = Locale(identifier: "ru_RU")
            f2.dateFormat = "LLLL yyyy"
            return f2.string(from: vm.selectedDate).capitalized
        }
    }

    private func shift(_ delta: Int) {
        let cal = Calendar.current
        switch mode {
        case .day:
            vm.shiftDay(delta)
        case .week:
            if let d = cal.date(byAdding: .day, value: 7 * delta, to: vm.selectedDate) { vm.selectedDate = d }
        case .month:
            if let d = cal.date(byAdding: .month, value: delta, to: vm.selectedDate) { vm.selectedDate = d }
        }
    }

    private func groupByDay(_ occ: [Occurrence]) -> [(Date, [Occurrence])] {
        let cal = Calendar.current
        let dict = Dictionary(grouping: occ) { o in cal.startOfDay(for: o.startDate) }
        return dict.keys.sorted().map { ($0, dict[$0]!.sorted { $0.startDate < $1.startDate }) }
    }

    private func monthGrid(range: (start: Date, end: Date), occurrences: [Occurrence]) -> some View {
        let cal = Calendar.current
        let firstWeekday = cal.component(.weekday, from: range.start) // 1..7
        let daysInMonth = cal.range(of: .day, in: .month, for: range.start)!.count
        let gridItems = Array(repeating: GridItem(.flexible()), count: 7)

        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        let weekdays: [String] = f.shortWeekdaySymbols ?? []

        let leading = max(0, firstWeekday - 1)

        return ScrollView {
            LazyVGrid(columns: gridItems, spacing: 8) {
                ForEach(weekdays, id: \.self) { wd in
                    Text(wd).font(.caption).foregroundStyle(.secondary)
                }

                ForEach(Array(0..<leading), id: \.self) { (_: Int) in
                    Color.clear.frame(height: 1)
                }

                ForEach(Array(1...daysInMonth), id: \.self) { (day: Int) in
                    let date = cal.date(byAdding: .day, value: day - 1, to: range.start)!
                    let has = occurrences.contains { cal.isDate($0.startDate, inSameDayAs: date) }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(day)")
                            .font(.headline)
                            .foregroundStyle(has ? .primary : .secondary)
                        if has {
                            Circle().fill(Color.accentColor).frame(width: 6, height: 6)
                        } else {
                            Spacer().frame(height: 6)
                        }
                    }
                    .padding(6)
                    .background(
                        cal.isDate(date, inSameDayAs: vm.selectedDate)
                        ? AnyShapeStyle(.thinMaterial)
                        : AnyShapeStyle(Color.clear)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
                    .onTapGesture { vm.selectedDate = date; mode = .day }
                }
            }
            .padding(.horizontal, 8)
        }
    }
}

private struct LessonIdBox: Identifiable {
    let id: UUID
}
