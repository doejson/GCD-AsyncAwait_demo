//
//  LanguagePickerViewController.swift
//  GCD
//

import UIKit

final class LanguagePickerViewController: LocalizedTableViewController {
    private let isInitialSelection: Bool
    private let languages = AppLanguage.allCases

    override var showsLanguageSwitcher: Bool { !isInitialSelection }

    init(isInitialSelection: Bool) {
        self.isInitialSelection = isInitialSelection
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "LanguageCell")
        tableView.rowHeight = 56
        tableView.sectionHeaderTopPadding = 12
        applyLocalizedTexts()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyLocalizedTexts()
    }

    private func applyLocalizedTexts() {
        title = L10n.t("languagePicker.title")
        navigationItem.hidesBackButton = isInitialSelection
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        languages.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        L10n.t("languagePicker.header")
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LanguageCell", for: indexPath)
        let language = languages[indexPath.row]

        var config = cell.defaultContentConfiguration()
        config.text = "\(language.flag) \(language.nativeName)"
        cell.contentConfiguration = config
        cell.accessoryType = language == LanguageManager.shared.currentLanguage ? .checkmark : .none
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let language = languages[indexPath.row]
        LanguageManager.shared.setLanguage(language)
        SceneDelegate.shared?.showMainMenu(animated: true)
    }
}
