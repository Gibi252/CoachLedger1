//
//  CoachLedgerApp.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import SwiftUI
import SwiftData

@main
struct CoachLedgerApp: App {
    @StateObject private var router = AppRouter()
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // связали router с delegate
        // (делаем в init, т.к. AppDelegate уже создан)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(router)
                .modelContainer(Persistence.container)
                .onAppear {
                    appDelegate.router = router
                }
        }
    }
}
