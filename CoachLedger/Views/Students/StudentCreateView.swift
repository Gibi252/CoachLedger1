//
//  StudentCreateView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct StudentCreateView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var fullName = ""
    @State private var balanceText = "0"
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Данные") {
                    TextField("Имя и фамилия *", text: $fullName)
                    TextField("Баланс уроков", text: $balanceText)
                        .keyboardType(.numberPad)
                    TextField("Заметка / телефон (опц.)", text: $note, axis: .vertical)
                }
            }
            .navigationTitle("Новый ученик")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Сохранить") { save() }
                        .disabled(fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let balance = Int(balanceText) ?? 0
        let student = Student(
            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            phoneOrNote: note.isEmpty ? nil : note,
            lessonsBalance: balance
        )
        context.insert(student)
        try? context.save()
        dismiss()
    }
}
