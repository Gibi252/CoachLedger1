//
//  LessonStatusHandler.swift
//  CoachLedger
//
//  Created by Георгий Бибилури on 22.02.26.
//

import Foundation

enum DeductDecision {
    case dontDeduct
    case deductKeepZero
}

struct LessonStatusResult {
    let newBalance: Int
    let didDeduct: Bool
    let toastMessage: String?
}

struct LessonStatusHandler {
    static func applyStatus(
        currentBalance: Int,
        status: LessonStatus,
        balanceWhenZeroDecision: DeductDecision
    ) -> LessonStatusResult {
        let balance = max(0, currentBalance)

        guard status.needsDeductLesson else {
            return LessonStatusResult(newBalance: balance, didDeduct: false, toastMessage: nil)
        }

        if balance > 0 {
            let newBalance = max(0, balance - 1)
            return LessonStatusResult(newBalance: newBalance, didDeduct: true, toastMessage: "Списан 1 урок. Осталось: \(newBalance)")
        } else {
            switch balanceWhenZeroDecision {
            case .dontDeduct:
                return LessonStatusResult(newBalance: 0, didDeduct: false, toastMessage: "Баланс 0. Списание не выполнено.")
            case .deductKeepZero:
                return LessonStatusResult(newBalance: 0, didDeduct: true, toastMessage: "Списан 1 урок (баланс остался 0).")
            }
        }
    }
}
