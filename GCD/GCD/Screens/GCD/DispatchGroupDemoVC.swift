//
//  DispatchGroupDemoVC.swift
//  GCD
//

import UIKit

final class DispatchGroupDemoVC: LocalizedViewController {

    private let progressView = DemoProgressView()
    private let loadButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let imageViews: [UIImageView] = (0..<4).map { _ in UIImageView() }

    private let urls = [
        "https://picsum.photos/100/100?random=1",
        "https://picsum.photos/100/100?random=2",
        "https://picsum.photos/100/100?random=3",
        "https://picsum.photos/100/100?random=4"
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.t("screen.dispatchGroup.title")
        view.backgroundColor = .systemBackground

        progressView.taskCount = 4

        loadButton.setTitle(L10n.t("screen.dispatchGroup.loadButton"), for: .normal)
        loadButton.addTarget(self, action: #selector(loadImages), for: .touchUpInside)

        statusLabel.text = L10n.t("screen.dispatchGroup.status.idle")
        statusLabel.textAlignment = .center

        let imagesStack = UIStackView(arrangedSubviews: imageViews)
        imagesStack.axis = .horizontal
        imagesStack.spacing = 8
        imagesStack.distribution = .fillEqually
        imageViews.forEach {
            $0.backgroundColor = .secondarySystemBackground
            $0.contentMode = .scaleAspectFill
            $0.clipsToBounds = true
            $0.heightAnchor.constraint(equalToConstant: 80).isActive = true
        }

        let stack = UIStackView(arrangedSubviews: [progressView, loadButton, statusLabel, imagesStack])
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

    @objc private func loadImages() {
        progressView.reset()
        imageViews.forEach { $0.image = nil }
        loadButton.isEnabled = false
        statusLabel.text = L10n.t("screen.dispatchGroup.status.loading")

        let group = DispatchGroup()
        let queue = DispatchQueue.global(qos: .userInitiated)

        for (index, urlString) in urls.enumerated() {
            group.enter()
            queue.async { [weak self] in
                self?.loadImage(urlString: urlString, index: index) {
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) { [weak self] in
            self?.loadButton.isEnabled = true
            self?.statusLabel.text = L10n.t("screen.dispatchGroup.status.done")
        }
    }

    private func loadImage(urlString: String, index: Int, completion: @escaping () -> Void) {
        DispatchQueue.main.async { [weak self] in
            self?.progressView.updateTask(id: index, progress: 0.3, status: L10n.t("status.loading"))
        }

        guard let url = URL(string: urlString) else {
            DispatchQueue.main.async { [weak self] in
                self?.progressView.updateTask(id: index, progress: 1, status: L10n.t("status.failed"))
                self?.imageViews[index].backgroundColor = .systemRed
            }
            completion()
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self = self, let data = data, let image = UIImage(data: data) else {
                DispatchQueue.main.async { [weak self] in
                    self?.progressView.updateTask(id: index, progress: 1, status: L10n.t("status.failed"))
                    self?.imageViews[index].backgroundColor = .systemRed
                }
                completion()
                return
            }
            DispatchQueue.main.async {
                self.progressView.updateTask(id: index, progress: 1, status: L10n.t("status.done"))
                self.imageViews[index].image = image
                self.imageViews[index].backgroundColor = .clear
            }
            completion()
        }.resume()
    }
}
