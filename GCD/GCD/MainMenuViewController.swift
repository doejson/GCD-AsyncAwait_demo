//
//  MainMenuViewController.swift
//  GCD
//

import UIKit

struct MenuItem {
    let title: String
    let subtitle: String
    let vcType: UIViewController.Type
}

final class MainMenuViewController: UITableViewController {

    private let sections: [(title: String, items: [MenuItem])] = [
        ("GCD", [
            MenuItem(title: "Serial vs Concurrent", subtitle: "Порядок выполнения задач в serial и concurrent очередях", vcType: SerialConcurrentDemoVC.self),
            MenuItem(title: "sync vs async", subtitle: "Блокировка UI при sync, отзывчивость при async", vcType: SyncAsyncDemoVC.self),
            MenuItem(title: "DispatchGroup", subtitle: "Ожидание завершения нескольких асинхронных задач", vcType: DispatchGroupDemoVC.self),
            MenuItem(title: "DispatchSemaphore", subtitle: "Ограничение количества параллельных задач", vcType: SemaphoreDemoVC.self),
            MenuItem(title: "WorkItem + Cancel", subtitle: "Кооперативная отмена через DispatchWorkItem", vcType: WorkItemCancelDemoVC.self),
            MenuItem(title: "Barrier Cache", subtitle: "Thread-safe запись через barrier в concurrent queue", vcType: BarrierCacheDemoVC.self)
        ]),
        ("OperationQueue", [
            MenuItem(title: "Dependencies Pipeline", subtitle: "Download → Decode → Persist → Update UI", vcType: DependenciesDemoVC.self),
            MenuItem(title: "maxConcurrentOperationCount", subtitle: "Ограничение параллельных операций", vcType: MaxConcurrentDemoVC.self),
            MenuItem(title: "Operation Cancel", subtitle: "Массовая отмена операций", vcType: OperationCancelDemoVC.self)
        ]),
        ("Async/Await", [
            MenuItem(title: "Task + await", subtitle: "Асинхронная загрузка без блокировки UI", vcType: TaskAwaitDemoVC.self),
            MenuItem(title: "TaskGroup", subtitle: "Параллельная загрузка нескольких задач", vcType: TaskGroupDemoVC.self),
            MenuItem(title: "Actors", subtitle: "Изоляция состояния через actor", vcType: ActorsDemoVC.self),
            MenuItem(title: "Continuations", subtitle: "Мост из callback API в async", vcType: ContinuationsDemoVC.self)
        ])
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Concurrency Demo"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].items.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].title
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        let item = sections[indexPath.section].items[indexPath.row]
        var config = cell.defaultContentConfiguration()
        config.text = item.title
        config.secondaryText = item.subtitle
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
