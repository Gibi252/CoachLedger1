//
//  SettingsView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI

struct SettingsView: View {
    @State private var vm = SettingsViewModel()
    var body: some View {
        Form {
            Section("Уроки") {
                Stepper("Дефолтная длительность: \(vm.defaultDurationMinutes) мин",
                        value: $vm.defaultDurationMinutes, in: 15...180, step: 5)
            }

            Section("Уведомления") {
                Toggle("Включить уведомления", isOn: $vm.notificationsEnabled)
                    .onChange(of: vm.notificationsEnabled) { _, newValue in
                        if newValue {
                            NotificationManager.shared.requestAuthorizationIfNeeded { _ in }
                        }
                    }

                Button("Запросить разрешение") {
                    NotificationManager.shared.requestAuthorizationIfNeeded { _ in }
                }
            }

            Section("Подсказка") {
                Text("Уведомление приходит в конце урока (start + duration).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Настройки")
    }
}
