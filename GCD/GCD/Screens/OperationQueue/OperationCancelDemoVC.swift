//
//  OperationCancelDemoVC.swift
//  GCD
//

import UIKit

private final class CancellableOperation: Operation {
    let taskId: Int
    weak var progressView: DemoProgressView?

    init(taskId: Int, progressView: DemoProgressView) {
        self.taskId = taskId
        self.progressView = progressView
    }

    override func main() {
        for step in 1...20 {
            if isCancelled {
                DispatchQueue.main.async { [weak self] in
                    self?.progressView?.setTaskStatus(id: self?.taskId ?? 0, status: "cancelled")
                }
                return
            }
            Thread.sleep(forTimeInterval: 0.1)
            let progress = Float(step) / 20
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.progressView?.updateTask(id: self.taskId, progress: progress, status: "\(step * 5)%")
            }
        }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.progressView?.updateTask(id: self.taskId, progress: 1, status: "done")
        }
    }
}

final class OperationCancelDemoVC: UIViewController {

    private let progressView = DemoProgressView()
    private let runButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let statusLabel = UILabel()

    private var operations: [Operation] = []
    private let queue = OperationQueue()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Operation Cancel"
        view.backgroundColor = .systemBackground

        progressView.taskCount = 10

        runButton.setTitle("Запустить 10 операций", for: .normal)
        runButton.addTarget(self, action: #selector(startOperations), for: .touchUpInside)

        cancelButton.setTitle("Отменить все", for: .normal)
        cancelButton.isEnabled = false
        cancelButton.addTarget(self, action: #selector(cancelAll), for: .touchUpInside)

        statusLabel.text = "Нажмите для запуска"
        statusLabel.textAlignment = .center

        let buttonsStack = UIStackView(arrangedSubviews: [runButton, cancelButton])
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 16
        buttonsStack.distribution = .fillEqually

        let stack = UIStackView(arrangedSubviews: [progressView, statusLabel, buttonsStack])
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

    @objc private func startOperations() {
        progressView.reset()
        runButton.isEnabled = false
        cancelButton.isEnabled = true
        statusLabel.text = "Выполняются..."

        let group = DispatchGroup()
        operations = (0..<10).map { i in
            group.enter()
            let op = CancellableOperation(taskId: i, progressView: progressView)
            op.completionBlock = { group.leave() }
            return op
        }

        queue.addOperations(operations, waitUntilFinished: false)
        group.notify(queue: .main) { [weak self] in
            self?.runButton.isEnabled = true
            self?.cancelButton.isEnabled = false
            self?.statusLabel.text = "Завершено или отменено"
        }
    }

    @objc private func cancelAll() {
        operations.forEach { $0.cancel() }
        statusLabel.text = "Отмена отправлена..."
    }
}
