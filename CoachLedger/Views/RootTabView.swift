//
//  RootTabView.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                CalendarDayListView()
            }
            .tabItem { Label("Календарь", systemImage: "calendar") }

            NavigationStack {
                StudentsListView()
            }
            .tabItem { Label("Ученики", systemImage: "person.2") }

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Настройки", systemImage: "gearshape") }
        }
    }
}
