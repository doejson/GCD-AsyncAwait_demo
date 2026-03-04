//
//  TaskGroupDemoVC.swift
//  GCD
//

import UIKit

final class TaskGroupDemoVC: LocalizedViewController {

    private let progressView = DemoProgressView()
    private let loadButton = UIButton(type: .system)
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.taskGroup.title")
        view.backgroundColor = .systemBackground

        progressView.taskCount = 5

        loadButton.setTitle(L10n.t("screen.taskGroup.loadButton"), for: .normal)
        loadButton.addTarget(self, action: #selector(loadImages), for: .touchUpInside)

        statusLabel.text = L10n.t("screen.taskGroup.status.idle")
        statusLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [progressView, statusLabel, loadButton])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    @objc private func loadImages() {
        progressView.reset()
        loadButton.isEnabled = false
        statusLabel.text = L10n.t("screen.taskGroup.status.loading")

        let urls = (1...5).map { "https://picsum.photos/100/100?random=\($0)" }

        Task { @MainActor in
            await withTaskGroup(of: (Int, Bool).self) { group in
                for (index, urlString) in urls.enumerated() {
                    group.addTask {
                        let success = await self.fetchImage(urlString: urlString, index: index)
                        return (index, success)
                    }
                }
                for await (index, success) in group {
                    await MainActor.run {
                        self.progressView.updateTask(id: index, progress: 1, status: success ? L10n.t("status.done") : L10n.t("status.failed"))
                    }
                }
            }
            statusLabel.text = L10n.t("screen.taskGroup.status.done")
            loadButton.isEnabled = true
        }
    }

    private func fetchImage(urlString: String, index: Int) async -> Bool {
        await MainActor.run {
            progressView.updateTask(id: index, progress: 0.3, status: L10n.t("status.loading"))
        }
        try? await Task.sleep(nanoseconds: UInt64.random(in: 200_000_000...800_000_000))
        guard let url = URL(string: urlString) else { return false }
        do {
            let (_, _) = try await URLSession.shared.data(from: url)
            return true
        } catch {
            return false
        }
    }
}
