//
//  CodeaProjectViewController.swift
//  ADriver
//
//  Created by Kreatywny Tomek Games on Saturday, 2 January 2027.
//  Copyright © Kreatywny Tomek Games. All rights reserved.
//

import UIKit
import CarbideKit
import LuaKit

class CodeaProjectViewController: UIViewController, LuaViewerContainer {

    let carbide: CarbideViewController

    init(url: URL) {
        CarbideView.isStandalone = true
        carbide = CarbideViewController(url: url, activityType: "exported-codea-project")

        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required dynamic init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        addChild(carbide)
        view.addSubview(carbide.view)
        carbide.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            carbide.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            carbide.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            carbide.view.topAnchor.constraint(equalTo: view.topAnchor),
            carbide.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        carbide.didMove(toParent: self)

        carbide.carbideView.outputBlock = { _, message in
            print(message)
        }

        carbide.loadAndPlay = { [weak self] in
            self?.loadProject()
        }

        loadProject()
    }

    override var childForStatusBarHidden: UIViewController? {
        carbide
    }

    override var childViewControllerForPointerLock: UIViewController? {
        carbide
    }

    // MARK: - Lua viewer API

    @objc var retainInLua: Bool { false }

    // There is no sidebar outside Codea, so every mode fills the screen
    @objc var mode = 1

    @objc var runtime: Int { 1 }

    @objc var showWarnings = true

    @objc var preferredFPS: Int {
        get { carbide.carbideView.preferredFPS }
        set { carbide.carbideView.preferredFPS = newValue }
    }

    @objc var displayStats: Bool {
        get { carbide.carbideView.displayStats }
        set { carbide.carbideView.displayStats = newValue }
    }

    @objc var drawOnRequest: Bool {
        get { carbide.carbideView.drawOnRequest }
        set { carbide.carbideView.drawOnRequest = newValue }
    }

    @objc override var prefersPointerLocked: Bool {
        get { carbide.prefersPointerLocked }
        set { carbide.prefersPointerLocked = newValue }
    }

    @objc var safeArea: UIEdgeInsets { carbide.safeArea }

    @objc var uniformResizing = false

    @objc var paused: Bool {
        get { carbide.paused }
        set { carbide.paused = newValue }
    }

    // An App Store app may not quit itself
    @objc func close() {}

    @objc func restart() {
        Task {
            await carbide.restart()
        }
    }

    @objc func snapshot() -> UIImage? { nil }

    @objc func resize(width: Int, height: Int) {}

    private func loadProject() {
        Task {
            do {
                try await carbide.loadProject()
            } catch {
                fatalError("Failed to load Codea project: \(error)")
            }
        }
    }
}
