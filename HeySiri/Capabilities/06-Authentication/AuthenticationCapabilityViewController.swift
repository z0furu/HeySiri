import LocalAuthentication
import UIKit

final class AuthenticationCapabilityViewController: CapabilityScrollViewController {
    private let resultLabel = makeBodyLabel("餘額預設隱藏。")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "06 驗證政策"
        addInteractiveHeader("種子帳戶（餘額需驗證後才顯示）")

        let panel = makePanel()
        let list = makeBodyLabel(SeedData.wallet.map { "• \($0.nickname)（\($0.branch)）" }.joined(separator: "\n"))
        let unlock = UIButton(type: .system)
        unlock.setTitle("以裝置驗證顯示餘額", for: .normal)
        unlock.addAction(UIAction { [weak self] _ in self?.unlock() }, for: .touchUpInside)

        let query = UIButton(type: .system)
        query.setTitle("模擬 Siri 查詢薪轉帳戶", for: .normal)
        query.addAction(UIAction { [weak self] _ in self?.simulateSiriQuery() }, for: .touchUpInside)

        let inner = UIStackView(arrangedSubviews: [list, unlock, query, resultLabel])
        inner.axis = .vertical
        inner.spacing = 10
        inner.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: panel.topAnchor, constant: 14),
            inner.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 14),
            inner.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -14),
            inner.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -14)
        ])
        stack.addArrangedSubview(panel)

        addGuide(CapabilityGuide(
            title: title ?? "",
            whatSiriCanDo: "用 `IntentAuthenticationPolicy` 要求 Siri 在朗讀或顯示敏感實體／屬性前先驗證。可設在 Intent、整個 Entity，或（iOS 27.3）單一 `@Property`。`.requiresLocalDeviceAuthentication` 要求解鎖本機；`.requiresAuthentication` 要求驗證身分。",
            boundaries: "屬性層級政策只影響 Siri 回應。若 Intent 的回傳值本身含敏感資料，還要在 Intent 上設定政策。不想給系統看的欄位應設 `visibility: .internal`。預設情況下，實體內容不需驗證就可能被呈現。",
            uikitTouchpoints: "UIKit 畫面可繼續用 Face ID / 裝置密碼保護自己的頁面；Siri 路徑則靠 Intent / Entity 政策。兩邊都要做，不能只鎖 UI。內部帳號代碼不要放進 DisplayRepresentation。",
            testPhrases: [
                "嘿 Siri，HeySiri 薪轉帳戶還有多少錢？",
                "查一下日常小額帳戶餘額",
                "我的 HeySiri 錢包裡有哪些帳戶？"
            ]
        ))
    }

    private func unlock() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            showBalances(prefix: "此模擬器可能未設定驗證，改為直接顯示：")
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "顯示 HeySiri 帳戶餘額") { [weak self] success, _ in
            DispatchQueue.main.async {
                if success {
                    self?.showBalances(prefix: "驗證成功：")
                } else {
                    self?.resultLabel.text = "驗證失敗，餘額維持隱藏。"
                }
            }
        }
    }

    private func simulateSiriQuery() {
        Task {
            guard let record = await WalletStore.shared.account(id: "wallet-salary") else { return }
            var intent = ReadWalletBalanceToolIntent()
            intent.account = WalletAccountEntity(record: record)
            do {
                _ = try await intent.perform()
                resultLabel.text = "Intent 已執行。實機上 Siri 會先要求本機驗證，因為 authenticationPolicy = .requiresLocalDeviceAuthentication。"
            } catch {
                resultLabel.text = "失敗：\(error.localizedDescription)"
            }
        }
    }

    private func showBalances(prefix: String) {
        let lines = SeedData.wallet.map { account in
            let amount = NumberFormatter.twd.string(from: NSDecimalNumber(decimal: account.balanceTWD)) ?? ""
            return "• \(account.nickname)：NT$ \(amount)"
        }
        resultLabel.text = ([prefix] + lines).joined(separator: "\n")
    }
}
