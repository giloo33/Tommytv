//
//  SceneDelegate.swift
//  KierO by Tomasz Ortyl / Kreatywny Tomek Games
//
//  iOS | Uruchamia projekt Codea (ADriver.codea). Dane aplikacji (storage.project) Codea zapisuje
//  w pliku .carbide_store_default.json w folderze projektu, a folder w paczce aplikacji jest tylko
//  do odczytu. Dlatego projekt działa z kopii w Application Support:
//  - kod i grafiki (*.lua, *.png, Info.plist…) są przy każdym starcie kopiowane z paczki
//    (po aktualizacji aplikacji od razu działa nowy kod),
//  - zapisane dane (.carbide_store_*, .carbide_storage*) nigdy nie są nadpisywane ani kasowane.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {

        guard let scene = (scene as? UIWindowScene) else { return }

        window = UIWindow(windowScene: scene)

        guard let bundled = Bundle.main.url(forResource: AppDelegate.codeaProjectName, withExtension: "codea") else {
            fatalError("Codea project not found")
        }
        let projectURL = SceneDelegate.writableProject(from: bundled) ?? bundled

        let container = UIViewController()
        container.view.backgroundColor = UIColor(red: 120/255, green: 53/255, blue: 212/255, alpha: 1)

        let codea = CodeaProjectViewController(url: projectURL)
        codea.view.accessibilityLabel = "CodeaRenderer"
        codea.view.translatesAutoresizingMaskIntoConstraints = false

        container.addChild(codea)
        container.view.addSubview(codea.view)
        codea.didMove(toParent: container)

        NSLayoutConstraint.activate([
            codea.view.leadingAnchor.constraint(equalTo: container.view.leadingAnchor),
            codea.view.trailingAnchor.constraint(equalTo: container.view.trailingAnchor),
            codea.view.topAnchor.constraint(equalTo: container.view.topAnchor),
            codea.view.bottomAnchor.constraint(equalTo: container.view.bottomAnchor)
        ])

        window?.rootViewController = container
        window?.makeKeyAndVisible()
    }

    /// Kopia projektu w Application Support; nil, gdy coś poszło nie tak (wtedy projekt z paczki).
    static func writableProject(from bundled: URL) -> URL? {
        let fm = FileManager.default
        guard let support = try? fm.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                        appropriateFor: nil, create: true) else { return nil }
        let dest = support.appendingPathComponent(bundled.lastPathComponent, isDirectory: true)
        do {
            try fm.createDirectory(at: dest, withIntermediateDirectories: true)
            let items = try fm.contentsOfDirectory(at: bundled, includingPropertiesForKeys: nil)
            for src in items {
                let name = src.lastPathComponent
                if isUserData(name) { continue }
                let dst = dest.appendingPathComponent(name)
                if fm.fileExists(atPath: dst.path) { try fm.removeItem(at: dst) }
                try fm.copyItem(at: src, to: dst)
            }
            return dest
        } catch {
            print("KierO: kopia projektu nie powiodła się: \(error)")
            return nil
        }
    }

    /// Pliki z danymi użytkownika (zapis Codea) – zostają między uruchomieniami i aktualizacjami.
    static func isUserData(_ name: String) -> Bool {
        return name.hasPrefix(".carbide_store_") || name.hasPrefix(".carbide_storage")
    }
}
