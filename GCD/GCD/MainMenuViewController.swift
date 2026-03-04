//
//  MainMenuViewController.swift
//  GCD
//

import UIKit

struct MenuItem {
    let titleKey: String
    let subtitleKey: String
    let vcType: UIViewController.Type
}

final class MainMenuViewController: LocalizedTableViewController {

    private let sections: [(titleKey: String, items: [MenuItem])] = [
        ("menu.section.gcd", [
            MenuItem(titleKey: "menu.gcd.serialConcurrent.title", subtitleKey: "menu.gcd.serialConcurrent.subtitle", vcType: SerialConcurrentDemoVC.self),
            MenuItem(titleKey: "menu.gcd.syncAsync.title", subtitleKey: "menu.gcd.syncAsync.subtitle", vcType: SyncAsyncDemoVC.self),
            MenuItem(titleKey: "menu.gcd.dispatchGroup.title", subtitleKey: "menu.gcd.dispatchGroup.subtitle", vcType: DispatchGroupDemoVC.self),
            MenuItem(titleKey: "menu.gcd.semaphore.title", subtitleKey: "menu.gcd.semaphore.subtitle", vcType: SemaphoreDemoVC.self),
            MenuItem(titleKey: "menu.gcd.workItemCancel.title", subtitleKey: "menu.gcd.workItemCancel.subtitle", vcType: WorkItemCancelDemoVC.self),
            MenuItem(titleKey: "menu.gcd.barrierCache.title", subtitleKey: "menu.gcd.barrierCache.subtitle", vcType: BarrierCacheDemoVC.self)
        ]),
        ("menu.section.operationQueue", [
            MenuItem(titleKey: "menu.operation.dependencies.title", subtitleKey: "menu.operation.dependencies.subtitle", vcType: DependenciesDemoVC.self),
            MenuItem(titleKey: "menu.operation.maxConcurrent.title", subtitleKey: "menu.operation.maxConcurrent.subtitle", vcType: MaxConcurrentDemoVC.self),
            MenuItem(titleKey: "menu.operation.cancel.title", subtitleKey: "menu.operation.cancel.subtitle", vcType: OperationCancelDemoVC.self)
        ]),
        ("menu.section.asyncAwait", [
            MenuItem(titleKey: "menu.async.taskAwait.title", subtitleKey: "menu.async.taskAwait.subtitle", vcType: TaskAwaitDemoVC.self),
            MenuItem(titleKey: "menu.async.taskGroup.title", subtitleKey: "menu.async.taskGroup.subtitle", vcType: TaskGroupDemoVC.self),
            MenuItem(titleKey: "menu.async.actors.title", subtitleKey: "menu.async.actors.subtitle", vcType: ActorsDemoVC.self),
            MenuItem(titleKey: "menu.async.continuations.title", subtitleKey: "menu.async.continuations.subtitle", vcType: ContinuationsDemoVC.self)
        ])
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("menu.screenTitle")
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].items.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        L10n.t(sections[section].titleKey)
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        let item = sections[indexPath.section].items[indexPath.row]
        var config = cell.defaultContentConfiguration()
        config.text = L10n.t(item.titleKey)
        config.secondaryText = L10n.t(item.subtitleKey)
        config.secondaryTextProperties.numberOfLines = 2
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = sections[indexPath.section].items[indexPath.row]
        let vc = item.vcType.init()
        navigationController?.pushViewController(vc, animated: true)
    }
}
