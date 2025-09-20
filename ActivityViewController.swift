//
//  ActivityViewController.swift
//  pushup guide test
//
//  Created by Thinakaran Senthilkumar on 2025-09-19.
//

import UIKit

class ActivityViewController: UIViewController {

    let pushupButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Push-Ups", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        button.tintColor = .white
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 15
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(startPushupSession), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        self.title = "Select Activity"

        view.addSubview(pushupButton)

        NSLayoutConstraint.activate([
            pushupButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pushupButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            pushupButton.widthAnchor.constraint(equalToConstant: 250),
            pushupButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    @objc func startPushupSession() {
        // TODO: Navigate to the live camera session view controller.
        let sessionVC = SessionViewController()
        self.navigationController?.pushViewController(sessionVC, animated: true)
    }
}
