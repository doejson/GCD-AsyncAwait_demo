//
//  SerialConcurrentDemoVC.swift
//  GCD
//

import UIKit

final class SerialConcurrentDemoVC: LocalizedViewController {

    private let progressView = DemoProgressView()
    private let serialButton = UIButton(type: .system)
    private let concurrentButton = UIButton(type: .system)
    private let logView = LogTextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.serialConcurrent.title")
        view.backgroundColor = .systemBackground

        progressView.taskCount = 5

        serialButton.setTitle(L10n.t("screen.serialConcurrent.serialButton"), for: .normal)
        serialButton.addTarget(self, action: #selector(runSerial), for: .touchUpInside)

        concurrentButton.setTitle(L10n.t("screen.serialConcurrent.concurrentButton"), for: .normal)
        concurrentButton.addTarget(self, action: #selector(runConcurrent), for: .touchUpInside)

        let buttonsStack = UIStackView(arrangedSubviews: [serialButton, concurrentButton])
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 16
        buttonsStack.distribution = .fillEqually

        logView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        let stack = UIStackView(arrangedSubviews: [progressView, buttonsStack, logView])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    @objc private func runSerial() {
        progressView.reset()
        logView.clear()
        logView.append(L10n.t("screen.serialConcurrent.log.serialStart"))
        serialButton.isEnabled = false
        concurrentButton.isEnabled = false

        let queue = DispatchQueue(label: "com.gcd.serial")
        let group = DispatchGroup()
        for i in 0..<5 {
            group.enter()
            queue.async { [weak self] in
                self?.runTask(id: i, delay: 0.5)
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            self?.serialButton.isEnabled = true
            self?.concurrentButton.isEnabled = true
            self?.logView.append(L10n.t("common.allTasksCompleted"))
        }
    }

    @objc private func runConcurrent() {
        progressView.reset()
        logView.clear()
        logView.append(L10n.t("screen.serialConcurrent.log.concurrentStart"))
        serialButton.isEnabled = false
        concurrentButton.isEnabled = false

        let queue = DispatchQueue(label: "com.gcd.concurrent", attributes: .concurrent)
        let group = DispatchGroup()
        for i in 0..<5 {
            group.enter()
            queue.async { [weak self] in
                let delay = Double.random(in: 0.3...0.8)
                self?.runTask(id: i, delay: delay)
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            self?.serialButton.isEnabled = true
            self?.concurrentButton.isEnabled = true
            self?.logView.append(L10n.t("common.allTasksCompleted"))
        }
    }

    private func runTask(id: Int, delay: Double) {
        DispatchQueue.main.async { [weak self] in
            self?.progressView.updateTask(id: id, progress: 0.2, status: L10n.t("status.running"))
        }
        Thread.sleep(forTimeInterval: delay)
        DispatchQueue.main.async { [weak self] in
            self?.progressView.updateTask(id: id, progress: 1, status: L10n.t("status.done"))
        }
    }
}
