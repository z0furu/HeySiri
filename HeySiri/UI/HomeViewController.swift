import UIKit

final class HomeViewController: UITableViewController {
    private let items = CapabilityCatalog.all

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "HeySiri"
        tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        navigationItem.prompt = "iOS 27.3 Siri AI × UIKit 參考範例"
    }

    override func numberOfSections(in tableView: UITableView) -> Int { 2 }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? 1 : items.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "建置狀態" : "八項能力"
    }

    override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        section == 0 ? SDKSupport.compilationSummary : "每個畫面都有種子資料、能力邊界、UIKit 串接點與台灣測試語句。"
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.accessibilityIdentifier = indexPath.section == 0 ? "buildStatus" : "capability.\(items[indexPath.row].id)"
        var content = cell.defaultContentConfiguration()
        if indexPath.section == 0 {
            content.text = SDKSupport.isSiriAIDeveloperPreviewCompiled ? "已編譯 27.3 Siri AI API" : "目前以 iOS 27.2 SDK 建置"
            content.secondaryText = "Xcode / SDK 細節見 README"
            content.image = UIImage(systemName: "hammer")
            cell.accessoryType = .none
            cell.selectionStyle = .none
        } else {
            let item = items[indexPath.row]
            content.text = "\(item.id)  \(item.title)"
            content.secondaryText = item.subtitle
            content.image = UIImage(systemName: "sparkles")
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        }
        cell.contentConfiguration = content
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.section == 1 else { return }
        navigationController?.pushViewController(items[indexPath.row].make(), animated: true)
    }
}
