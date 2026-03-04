//
//  L10n.swift
//  GCD
//

import Foundation

enum L10n {
    static func t(_ key: String) -> String {
        LanguageManager.shared.localizedString(forKey: key)
    }

    static func f(_ key: String, _ args: CVarArg...) -> String {
        let locale = Locale(identifier: LanguageManager.shared.currentLanguage.rawValue)
        return String(format: t(key), locale: locale, arguments: args)
    }
}
