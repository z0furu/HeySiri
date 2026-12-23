import Foundation

actor WalletStore {
    static let shared = WalletStore()

    private var accounts: [WalletAccount] = []

    func bootstrap(_ accounts: [WalletAccount]) {
        if self.accounts.isEmpty {
            self.accounts = accounts
        }
    }

    func allAccounts() -> [WalletAccount] { accounts }

    func account(id: String) -> WalletAccount? {
        accounts.first { $0.id == id }
    }
}
