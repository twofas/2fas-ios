//
//  This file is part of the 2FAS iOS app (https://github.com/twofas/2fas-ios)
//  Copyright © 2026 Two Factor Authentication Service, Inc.
//  Contributed by Zbigniew Cisiński. All rights reserved.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program. If not, see <https://www.gnu.org/licenses/>
//

import Foundation
import Common

/// The app lock settings, the wrong PIN count, the lockout and the sort order, kept in the app group so the app and
/// its extensions count the wrong PINs together and see the same lockout.
final class AppLockSharedStorage: AppLockStateStoring {
    enum Keys: String, CaseIterable {
        case appLockAttempts
        case appLockBlockTime
        case lockAppUntil
        case failedPINAttempts
        case sortType
    }

    private let shared: UserDefaults

    /// - Parameter legacy: Where the main app kept these values before (the standard `UserDefaults`). What's there
    /// is moved to `shared` – unless `shared` already has a value for the key – and removed. `nil` in an extension.
    init(shared: UserDefaults, legacy: UserDefaults?) {
        self.shared = shared
        if let legacy {
            migrate(from: legacy)
        }
    }

    var appLockAttempts: AppLockAttempts? {
        guard let value = shared.string(forKey: Keys.appLockAttempts.rawValue) else { return nil }
        return AppLockAttempts(rawValue: value)
    }

    func setAppLockAttempts(_ value: AppLockAttempts) {
        shared.set(value.rawValue, forKey: Keys.appLockAttempts.rawValue)
        shared.synchronize()
    }

    var appLockBlockTime: AppLockBlockTime? {
        guard let value = shared.string(forKey: Keys.appLockBlockTime.rawValue) else { return nil }
        return AppLockBlockTime(rawValue: value)
    }

    func setAppLockBlockTime(_ value: AppLockBlockTime) {
        shared.set(value.rawValue, forKey: Keys.appLockBlockTime.rawValue)
        shared.synchronize()
    }

    var lockAppUntil: Date? {
        guard shared.object(forKey: Keys.lockAppUntil.rawValue) != nil else { return nil }
        return Date(timeIntervalSince1970: shared.double(forKey: Keys.lockAppUntil.rawValue))
    }

    func setLockAppUntil(date: Date) {
        shared.set(date.timeIntervalSince1970, forKey: Keys.lockAppUntil.rawValue)
        shared.synchronize()
    }

    func clearLockAppUntil() {
        shared.removeObject(forKey: Keys.lockAppUntil.rawValue)
        shared.synchronize()
    }

    var failedPINAttempts: Int {
        shared.integer(forKey: Keys.failedPINAttempts.rawValue)
    }

    func setFailedPINAttempts(_ value: Int) {
        shared.set(value, forKey: Keys.failedPINAttempts.rawValue)
        shared.synchronize()
    }

    var sortType: SortType? {
        guard let value = shared.string(forKey: Keys.sortType.rawValue) else { return nil }
        return SortType(rawValue: value)
    }

    func setSortType(_ sortType: SortType) {
        shared.set(sortType.rawValue, forKey: Keys.sortType.rawValue)
        shared.synchronize()
    }

    // The process state of a biometry prompt is kept by `MainRepositoryImpl`
    func biometryAuthenticationStarted() {}
    func biometryAuthenticationEnded() {}

    func clearAll() {
        Keys.allCases.forEach { shared.removeObject(forKey: $0.rawValue) }
        shared.synchronize()
    }
}

private extension AppLockSharedStorage {
    func migrate(from legacy: UserDefaults) {
        let legacyKeys = Keys.allCases.filter { legacy.object(forKey: $0.rawValue) != nil }
        guard !legacyKeys.isEmpty else { return }
        legacyKeys.forEach { key in
            if shared.object(forKey: key.rawValue) == nil {
                shared.set(legacy.object(forKey: key.rawValue), forKey: key.rawValue)
            }
            legacy.removeObject(forKey: key.rawValue)
        }
        shared.synchronize()
        legacy.synchronize()
    }
}
