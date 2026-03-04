//
//  Localization.swift
//  GCD
//

import UIKit

enum AppLanguage: String, CaseIterable {
    case en
    case ru
    case es

    var prefix: String {
        rawValue.uppercased()
    }

    var flag: String {
        switch self {
        case .en: return "🇺🇸"
        case .ru: return "🇷🇺"
        case .es: return "🇪🇸"
        }
    }

    var nativeName: String {
        switch self {
        case .en: return "English"
        case .ru: return "Русский"
        case .es: return "Español"
        }
    }
}

final class LanguageManager {
    static let shared = LanguageManager()

    private let selectedLanguageKey = "selectedAppLanguage"

    private(set) var currentLanguage: AppLanguage

    var hasSavedSelection: Bool {
        UserDefaults.standard.string(forKey: selectedLanguageKey) != nil
    }

    private init() {
        if let stored = UserDefaults.standard.string(forKey: selectedLanguageKey),
           let language = AppLanguage(rawValue: stored) {
            currentLanguage = language
            return
        }

        if let preferredCode = Locale.preferredLanguages.first?.prefix(2),
           let preferredLanguage = AppLanguage(rawValue: String(preferredCode)) {
            currentLanguage = preferredLanguage
        } else {
            currentLanguage = .en
        }
    }

    func setLanguage(_ language: AppLanguage) {
        guard language != currentLanguage || !hasSavedSelection else { return }
        currentLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: selectedLanguageKey)
    }

    func localizedString(forKey key: String) -> String {
        guard let path = Bundle.main.path(forResource: currentLanguage.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
        }
        return bundle.localizedString(forKey: key, value: nil, table: nil)
    }
}

class LocalizedViewController: UIViewController {
    var showsLanguageSwitcher: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureLanguageSwitcherIfNeeded()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateLanguageSwitcher()
    }

    private func configureLanguageSwitcherIfNeeded() {
        guard showsLanguageSwitcher else { return }
        updateLanguageSwitcher()
    }

    private func updateLanguageSwitcher() {
        guard showsLanguageSwitcher else {
            navigationItem.rightBarButtonItem = nil
            return
        }

        let button = UIBarButtonItem(
            image: UIImage(systemName: "globe"),
            style: .plain,
            target: self,
            action: #selector(didTapLanguageSwitcher)
        )
        button.accessibilityLabel = L10n.f("common.languageSwitcher.accessibility", LanguageManager.shared.currentLanguage.prefix)
        navigationItem.rightBarButtonItem = button
    }

    @objc private func didTapLanguageSwitcher(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(
            title: L10n.t("common.languageSwitcher.title"),
            message: nil,
            preferredStyle: .actionSheet
        )

        for language in AppLanguage.allCases {
            let isCurrent = language == LanguageManager.shared.currentLanguage
            let title = "\(language.flag) \(language.nativeName) (\(language.prefix))"
            let itemTitle = isCurrent ? "\(title) ✓" : title
            alert.addAction(UIAlertAction(title: itemTitle, style: .default) { _ in
                LanguageManager.shared.setLanguage(language)
                SceneDelegate.shared?.showMainMenu(animated: true)
            })
        }

        alert.addAction(UIAlertAction(title: L10n.t("common.cancel"), style: .cancel))
        alert.popoverPresentationController?.barButtonItem = sender
        present(alert, animated: true)
    }
}

class LocalizedTableViewController: UITableViewController {
    var showsLanguageSwitcher: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureLanguageSwitcherIfNeeded()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateLanguageSwitcher()
    }

    private func configureLanguageSwitcherIfNeeded() {
        guard showsLanguageSwitcher else { return }
        updateLanguageSwitcher()
    }

    private func updateLanguageSwitcher() {
        guard showsLanguageSwitcher else {
            navigationItem.rightBarButtonItem = nil
            return
        }

        let button = UIBarButtonItem(
            image: UIImage(systemName: "globe"),
            style: .plain,
            target: self,
            action: #selector(didTapLanguageSwitcher)
        )
        button.accessibilityLabel = L10n.f("common.languageSwitcher.accessibility", LanguageManager.shared.currentLanguage.prefix)
        navigationItem.rightBarButtonItem = button
    }

    @objc private func didTapLanguageSwitcher(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(
            title: L10n.t("common.languageSwitcher.title"),
            message: nil,
            preferredStyle: .actionSheet
        )

        for language in AppLanguage.allCases {
            let isCurrent = language == LanguageManager.shared.currentLanguage
            let title = "\(language.flag) \(language.nativeName) (\(language.prefix))"
            let itemTitle = isCurrent ? "\(title) ✓" : title
            alert.addAction(UIAlertAction(title: itemTitle, style: .default) { _ in
                LanguageManager.shared.setLanguage(language)
                SceneDelegate.shared?.showMainMenu(animated: true)
            })
        }

        alert.addAction(UIAlertAction(title: L10n.t("common.cancel"), style: .cancel))
        alert.popoverPresentationController?.barButtonItem = sender
        present(alert, animated: true)
    }
}
