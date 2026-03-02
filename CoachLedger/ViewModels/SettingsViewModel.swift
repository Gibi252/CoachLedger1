//
//  SettingsViewModel.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation
import SwiftUI

final class SettingsViewModel {
    @AppStorage("defaultDurationMinutes") var defaultDurationMinutes: Int = 45
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
}

