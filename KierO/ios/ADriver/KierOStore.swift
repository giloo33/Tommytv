//
//  KierOStore.swift
//  KierO by Tomasz Ortyl / Kreatywny Tomek Games
//
//  iOS | Zakupy w App Store (StoreKit 2): dwa jednorazowe produkty, tak jak na Androidzie
//  (KierOBilling.java): "full_version" (tryb kierowcy, 14 dni próby) i "employer_version"
//  (tryb pracodawcy, 7 dni próby; odblokowuje też tryb kierowcy).
//  Lua (Main.lua, K.iosLicense) woła: objc.KierOStore.shared, :start(), :buy_(id), :restore()
//  i co chwilę czyta :snapshot() – tekst w tym samym formacie co billing.txt na Androidzie:
//  owned=1, employer=0, status=..., price=..., price2=..., lang=pl, seq=N.
//

import Foundation
import StoreKit

// Projekt ma domyślnie MainActor, a Lua woła z własnego wątku – stąd nonisolated i blokada.
@objc(KierOStore)
nonisolated final class KierOStore: NSObject, @unchecked Sendable {

    @objc static let shared = KierOStore()

    static let driverID = "full_version"
    static let employerID = "employer_version"

    private let lock = NSLock()
    private var owned = false
    private var employer = false
    private var status = "idle"
    private var price = ""
    private var price2 = ""
    private var seq = 0
    private var started = false
    private var products: [String: Product] = [:]
    private var updates: Task<Void, Never>?

    private override init() { super.init() }

    // MARK: - API dla Lua

    /// Wczytuje ceny i posiadane zakupy; słucha transakcji z App Store (np. zatwierdzonych później).
    @objc func start() {
        lock.lock()
        let first = !started
        started = true
        lock.unlock()
        if first {
            updates = Task.detached { [weak self] in
                for await result in Transaction.updates {
                    await self?.handle(result)
                }
            }
        }
        Task { [weak self] in
            await self?.loadProducts()
            await self?.refreshEntitlements()
        }
    }

    /// Kupno produktu: "full_version" albo "employer_version".
    @objc func buy(_ id: String) {
        set(status: "buying")
        Task { [weak self] in
            guard let self else { return }
            if self.product(id) == nil { await self.loadProducts() }
            guard let product = self.product(id) else {
                self.set(status: "unavailable")
                return
            }
            do {
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    await self.handle(verification)
                    self.set(status: "ok")
                case .pending:
                    self.set(status: "pending")
                case .userCancelled:
                    self.set(status: "cancel")
                @unknown default:
                    self.set(status: "error")
                }
            } catch {
                self.set(status: "error")
            }
        }
    }

    /// „Przywróć zakup” – wymagane przez Apple.
    @objc func restore() {
        set(status: "buying")
        Task { [weak self] in
            guard let self else { return }
            do { try await AppStore.sync() } catch {
                await self.refreshEntitlements()
                self.set(status: self.hasAny() ? "ok" : "error")
                return
            }
            await self.refreshEntitlements()
            self.set(status: self.hasAny() ? "ok" : "notfound")
        }
    }

    /// Stan jako tekst (czytany z Lua kilka razy na sekundę).
    @objc func snapshot() -> String {
        lock.lock()
        defer { lock.unlock() }
        let lang = Locale.preferredLanguages.first.map { String($0.prefix(2)).lowercased() } ?? ""
        return "seq=\(seq)\nowned=\(owned ? 1 : 0)\nemployer=\(employer ? 1 : 0)\nstatus=\(status)\nprice=\(price)\nprice2=\(price2)\nlang=\(lang)\n"
    }

    // MARK: - Wnętrze

    private func product(_ id: String) -> Product? {
        lock.lock()
        defer { lock.unlock() }
        return products[id]
    }

    private func hasAny() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return owned || employer
    }

    private func set(status value: String) {
        lock.lock()
        status = value
        seq += 1
        lock.unlock()
    }

    private func loadProducts() async {
        do {
            let list = try await Product.products(for: [Self.driverID, Self.employerID])
            lock.lock()
            for p in list {
                products[p.id] = p
                if p.id == Self.driverID { price = p.displayPrice }
                if p.id == Self.employerID { price2 = p.displayPrice }
            }
            seq += 1
            lock.unlock()
        } catch {
            set(status: "unavailable")
        }
    }

    private func refreshEntitlements() async {
        var driver = false
        var emp = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, t.revocationDate == nil {
                if t.productID == Self.driverID { driver = true }
                if t.productID == Self.employerID { emp = true }
            }
        }
        lock.lock()
        // Zakup raz zapamiętany zostaje (Lua trzyma go też u siebie).
        owned = owned || driver
        employer = employer || emp
        seq += 1
        lock.unlock()
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let t) = result else { return }
        if t.revocationDate == nil {
            lock.lock()
            if t.productID == Self.driverID { owned = true }
            if t.productID == Self.employerID { employer = true }
            seq += 1
            lock.unlock()
        }
        await t.finish()
    }
}
