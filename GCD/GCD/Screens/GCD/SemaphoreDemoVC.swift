//
//  SemaphoreDemoVC.swift
//  GCD
//

import UIKit

final class SemaphoreDemoVC: LocalizedViewController {

    private let progressView = DemoProgressView()
    private let slider = UISlider()
    private let sliderLabel = UILabel()
    private let runButton = UIButton(type: .system)
    private let activeLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.semaphore.title")
        view.backgroundColor = .systemBackground

        progressView.taskCount = 8

        slider.minimumValue = 1
        slider.maximumValue = 4
        slider.value = 2
        slider.isContinuous = true
        slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)

        sliderLabel.text = L10n.f("screen.semaphore.maxConcurrent", 2)
        runButton.setTitle(L10n.t("screen.semaphore.runButton"), for: .normal)
        runButton.addTarget(self, action: #selector(runTasks), for: .touchUpInside)

        activeLabel.text = L10n.f("screen.semaphore.activeCount", 0)
        activeLabel.font = .monospacedSystemFont(ofSize: 14, weight: .medium)

        let sliderStack = UIStackView(arrangedSubviews: [sliderLabel, slider])
        sliderStack.axis = .vertical
        sliderStack.spacing = 4

        let stack = UIStackView(arrangedSubviews: [progressView, sliderStack, activeLabel, runButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    @objc private func sliderChanged() {
        let value = Int(slider.value)
        sliderLabel.text = L10n.f("screen.semaphore.maxConcurrent", value)
    }

    @objc private func runTasks() {
        progressView.reset()
        runButton.isEnabled = false

        let maxConcurrent = Int(slider.value)
        let semaphore = DispatchSemaphore(value: maxConcurrent)
        let queue = DispatchQueue.global(qos: .userInitiated)
        let group = DispatchGroup()

        var activeCount = 0
        let lock = NSLock()

        for i in 0..<8 {
            group.enter()
            queue.async { [weak self] in
                semaphore.wait()
                lock.lock()
                activeCount += 1
                let current = activeCount
                lock.unlock()

                DispatchQueue.main.async {
                    self?.activeLabel.text = L10n.f("screen.semaphore.activeCount", current)
                    self?.progressView.updateTask(id: i, progress: 0.5, status: L10n.t("status.running"))
                }

                Thread.sleep(forTimeInterval: Double.random(in: 0.5...1))

                lock.lock()
                activeCount -= 1
                let after = activeCount
                lock.unlock()
                semaphore.signal()

                DispatchQueue.main.async {
                    self?.activeLabel.text = L10n.f("screen.semaphore.activeCount", after)
                    self?.progressView.updateTask(id: i, progress: 1, status: L10n.t("status.done"))
                }
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            self?.runButton.isEnabled = true
            self?.activeLabel.text = L10n.f("screen.semaphore.activeCount", 0)
        }
    }
}
