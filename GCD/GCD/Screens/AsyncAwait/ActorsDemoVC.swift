//
//  ActorsDemoVC.swift
//  GCD
//

import UIKit

private actor Counter {
    var value: Int = 0

    func increment() {
        value += 1
    }

    func read() -> Int {
        value
    }
}

final class ActorsDemoVC: UIViewController {

    private let valueLabel = UILabel()
    private let incrementButton = UIButton(type: .system)
    private let readButton = UIButton(type: .system)
    private let logView = LogTextView()

    private let counter = Counter()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Actors"
        view.backgroundColor = .systemBackground

        valueLabel.text = "Значение: 0"
        valueLabel.font = .monospacedSystemFont(ofSize: 24, weight: .bold)
        valueLabel.textAlignment = .center

        incrementButton.setTitle("Increment", for: .normal)
        incrementButton.addTarget(self, action: #selector(increment), for: .touchUpInside)

        readButton.setTitle("Read", for: .normal)
        readButton.addTarget(self, action: #selector(read), for: .touchUpInside)

        logView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        let buttonsStack = UIStackView(arrangedSubviews: [incrementButton, readButton])
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 16
        buttonsStack.distribution = .fillEqually

        let stack = UIStackView(arrangedSubviews: [valueLabel, buttonsStack, logView])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    @objc private func increment() {
        Task {
            await counter.increment()
            let value = await counter.read()
            await MainActor.run {
                valueLabel.text = "Значение: \(value)"
                logView.append("Increment → \(value)")
            }
        }
    }

    @objc private func read() {
        Task {
            let value = await counter.read()
            await MainActor.run {
                valueLabel.text = "Значение: \(value)"
                logView.append("Read → \(value)")
            }
        }
    }
}
