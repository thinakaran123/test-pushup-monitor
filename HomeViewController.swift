//
//  HomeViewController.swift
//  pushup guide test
//
//  Created by Thinakaran Senthilkumar on 2025-09-19.
//

import UIKit

class HomeViewController: UIViewController {

    let startButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Start Session", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        button.tintColor = .white
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 15
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(startSessionTapped), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        self.title = "Push-Up Counter"

        view.addSubview(startButton)

        NSLayoutConstraint.activate([
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            startButton.widthAnchor.constraint(equalToConstant: 250),
            startButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    @objc func startSessionTapped() {
        let activityVC = ActivityViewController()
        self.navigationController?.pushViewController(activityVC, animated: true)
    }
}
