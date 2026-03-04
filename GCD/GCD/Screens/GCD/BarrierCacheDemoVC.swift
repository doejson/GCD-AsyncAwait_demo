//
//  BarrierCacheDemoVC.swift
//  GCD
//

import UIKit

final class BarrierCacheDemoVC: LocalizedViewController {

    private let logView = LogTextView()
    private let readButton = UIButton(type: .system)
    private let writeButton = UIButton(type: .system)
    private let concurrentReadButton = UIButton(type: .system)

    private let cacheQueue = DispatchQueue(label: "com.gcd.cache", attributes: .concurrent)
    private var cache: [String: String] = [:]
    private var writeCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.barrierCache.title")
        view.backgroundColor = .systemBackground

        readButton.setTitle(L10n.t("screen.barrierCache.readButton"), for: .normal)
        readButton.addTarget(self, action: #selector(doRead), for: .touchUpInside)

        writeButton.setTitle(L10n.t("screen.barrierCache.writeButton"), for: .normal)
        writeButton.addTarget(self, action: #selector(doWrite), for: .touchUpInside)

        concurrentReadButton.setTitle(L10n.t("screen.barrierCache.concurrentReadButton"), for: .normal)
        concurrentReadButton.addTarget(self, action: #selector(doConcurrentReads), for: .touchUpInside)

        let buttonsStack = UIStackView(arrangedSubviews: [readButton, writeButton, concurrentReadButton])
        buttonsStack.axis = .vertical
        buttonsStack.spacing = 8

        logView.heightAnchor.constraint(equalToConstant: 200).isActive = true

        let stack = UIStackView(arrangedSubviews: [buttonsStack, logView])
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

    @objc private func doRead() {
        cacheQueue.async { [weak self] in
            let key = "key"
            let value = self?.cache[key] ?? "nil"
            DispatchQueue.main.async {
                self?.logView.append(L10n.f("screen.barrierCache.log.read", key, value))
            }
        }
    }

    @objc private func doWrite() {
        cacheQueue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            self.writeCount += 1
            let value = "value_\(self.writeCount)"
            self.cache["key"] = value
            DispatchQueue.main.async {
                self.logView.append(L10n.f("screen.barrierCache.log.write", value))
            }
        }
    }

    @objc private func doConcurrentReads() {
        logView.append(L10n.t("screen.barrierCache.log.concurrentStart"))
        for i in 0..<5 {
            cacheQueue.async { [weak self] in
                let key = "key"
                let value = self?.cache[key] ?? "nil"
                DispatchQueue.main.async {
                    self?.logView.append(L10n.f("screen.barrierCache.log.readNumbered", i + 1, value))
                }
            }
        }
    }
}
