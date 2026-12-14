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

import Common

extension PINEntryPresenting {
    /// What a PIN screen says while too many wrong PINs keep the input locked
    func lockTimeMessage(secondsTillUnlock lockTime: Int) -> String {
        if lockTime <= 0 {
            return T.Security.tooManyAttemptsError
        }
        let minute = 60
        if lockTime < 2 * minute {
            return T.Security.tooManyAttemptsError2
        }
        return T.Security.tooManyAttemptsTryAgainAfter("\(lockTime / minute)")
    }
}
