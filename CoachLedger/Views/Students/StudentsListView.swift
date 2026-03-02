//
//  StudentsListView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct StudentsListView: View {
    @Environment(\.modelContext) private var context
    @State private var searchText: String = ""
    @State private var showCreate = false

    var body: some View {
        List {
            ForEach(filteredStudents()) { s in
                NavigationLink {
                    StudentDetailView(studentId: s.id)
                } label: {
                    VStack(alignment: .leading) {
                        Text(s.fullName).font(.headline)
                        Text("Баланс: \(s.lessonsBalance)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if filteredStudents().isEmpty {
                ContentUnavailableView("Нет учеников", systemImage: "person.crop.circle.badge.plus", description: Text("Добавьте ученика кнопкой +"))
            }
        }
        .navigationTitle("Ученики")
        .searchable(text: $searchText, prompt: "Поиск по имени")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showCreate = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showCreate) {
            StudentCreateView()
        }
    }

    private func filteredStudents() -> [Student] {
        let d = FetchDescriptor<Student>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.fullName, order: .forward)]
        )
        let all = (try? context.fetch(d)) ?? []
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return all }
        let q = searchText.lowercased()
        return all.filter { $0.fullName.lowercased().contains(q) }
    }
}
