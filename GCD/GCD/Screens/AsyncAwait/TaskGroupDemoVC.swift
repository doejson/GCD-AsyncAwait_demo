//
//  TaskGroupDemoVC.swift
//  GCD
//

import UIKit

final class TaskGroupDemoVC: UIViewController {

    private let progressView = DemoProgressView()
    private let loadButton = UIButton(type: .system)
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "TaskGroup"
        view.backgroundColor = .systemBackground

        progressView.taskCount = 5

        loadButton.setTitle("Параллельная загрузка 5 URL", for: .normal)
        loadButton.addTarget(self, action: #selector(loadImages), for: .touchUpInside)

        statusLabel.text = "Нажмите для загрузки"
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
        statusLabel.text = "Загрузка параллельно..."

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
                        self.progressView.updateTask(id: index, progress: 1, status: success ? "done" : "failed")
                    }
                }
            }
            statusLabel.text = "Все загружены!"
            loadButton.isEnabled = true
        }
    }

    private func fetchImage(urlString: String, index: Int) async -> Bool {
        await MainActor.run {
            progressView.updateTask(id: index, progress: 0.3, status: "loading")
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
