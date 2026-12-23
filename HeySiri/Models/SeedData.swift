import Foundation

enum SeedData {
    static let personalAccount = AccountRecord(id: "account-personal", name: "個人")
    static let workAccount = AccountRecord(id: "account-work", name: "工作")

    static let folders: [FolderRecord] = [
        FolderRecord(id: "folder-life", name: "生活", parentFolderID: nil),
        FolderRecord(id: "folder-food", name: "食譜", parentFolderID: "folder-life"),
        FolderRecord(id: "folder-work", name: "工作", parentFolderID: nil),
        FolderRecord(id: "folder-travel", name: "旅行", parentFolderID: nil)
    ]

    static let notes: [NoteRecord] = [
        NoteRecord(
            id: "note-xiangshan",
            title: "週末象山步道",
            body: "週六早上七點從象山站出發。記得帶水，山頂可以看台北 101。若下雨就改去松菸。",
            folderID: "folder-travel",
            isPinned: true,
            createdAt: Date(timeIntervalSince1970: 1_798_000_000),
            updatedAt: Date(timeIntervalSince1970: 1_798_200_000)
        ),
        NoteRecord(
            id: "note-sanbeiji",
            title: "三杯雞食譜",
            body: "雞腿切塊、薑片、蒜頭、九層塔。麻油爆香後加醬油、米酒、冰糖，收汁後放入九層塔。家人上次說想一起做。",
            folderID: "folder-food",
            isPinned: true,
            createdAt: Date(timeIntervalSince1970: 1_797_500_000),
            updatedAt: Date(timeIntervalSince1970: 1_798_100_000)
        ),
        NoteRecord(
            id: "note-standup",
            title: "週會待辦",
            body: "1. 更新 HeySiri 整合筆記\n2. 確認 Spotlight 索引\n3. 準備台灣用語測試句",
            folderID: "folder-work",
            isPinned: false,
            createdAt: Date(timeIntervalSince1970: 1_798_050_000),
            updatedAt: Date(timeIntervalSince1970: 1_798_050_000)
        ),
        NoteRecord(
            id: "note-mrt",
            title: "捷運加值提醒",
            body: "悠遊卡餘額低於 100 元時，在台北車站或超商加值。通勤常用板南線。",
            folderID: "folder-life",
            isPinned: false,
            createdAt: Date(timeIntervalSince1970: 1_797_800_000),
            updatedAt: Date(timeIntervalSince1970: 1_797_900_000)
        )
    ]

    static let journals: [JournalRecord] = [
        JournalRecord(
            id: "journal-yongkang",
            title: "永康街午後",
            message: "在永康街喝了一杯淺焙，把象山行程寫進備忘錄。天氣很好，適合週末出門。",
            entryDate: Date(timeIntervalSince1970: 1_798_150_000)
        ),
        JournalRecord(
            id: "journal-family",
            title: "家人想做三杯雞",
            message: "媽媽傳訊息說這週想一起做三杯雞，我把食譜存進 HeySiri。",
            entryDate: Date(timeIntervalSince1970: 1_798_080_000)
        )
    ]

    static let wallet: [WalletAccount] = [
        WalletAccount(
            id: "wallet-salary",
            nickname: "薪轉帳戶",
            branch: "台北信義分行",
            balanceTWD: 128_560,
            routingNumber: "INTERNAL-ONLY-812"
        ),
        WalletAccount(
            id: "wallet-easy",
            nickname: "日常小額",
            branch: "數位帳戶",
            balanceTWD: 3_420,
            routingNumber: "INTERNAL-ONLY-013"
        )
    ]

    static func bootstrapIfNeeded() async {
        await NoteStore.shared.bootstrap(
            notes: notes,
            folders: folders,
            accounts: [personalAccount, workAccount]
        )
        await JournalStore.shared.bootstrap(journals)
        await WalletStore.shared.bootstrap(wallet)
    }
}
