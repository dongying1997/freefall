import Foundation
import Testing
@testable import FreefallCore

@Suite struct LocalizationTests {
    /// The resource is read from the checkout, so the test does not depend on
    /// the test runner having the app bundle as its main bundle.
    static let appResources = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Resources")
    static let chinese = appResources.appendingPathComponent("zh-Hans.lproj")

    @Test func chineseIsTheAppsDevelopmentLanguage() throws {
        let data = try Data(contentsOf: Self.appResources.appendingPathComponent("Freefall-Info.plist"))
        let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        let region: String? = plist?["CFBundleDevelopmentRegion"] as? String
        let localizations: [String]? = plist?["CFBundleLocalizations"] as? [String]
        #expect(region == "zh-Hans")
        #expect(localizations == ["zh-Hans"])
        let bundle = Bundle(path: Self.chinese.path)
        #expect(bundle != nil)
        guard let bundle else { return }
        #expect(bundle.localizedString(forKey: "Settings", value: nil, table: nil) == "设置")
        #expect(bundle.localizedString(forKey: "History", value: nil, table: nil) == "历史")
    }

    @Test func chineseCopyCoversTheInterface() {
        let file = Self.chinese.appendingPathComponent("Localizable.strings").path
        let table = NSDictionary(contentsOfFile: file) as? [String: String]
        #expect(table != nil)
        guard let table else { return }
        #expect(table.count > 700)
        #expect(table["Ask Freefall to do something"] == "让 Freefall 做点什么")
        #expect(table["Continue"] == "继续")
        #expect(table["Back"] == "返回")
        #expect(table["Settings"] == "设置")
        #expect(table["What is sent, and to whom"] == "会发送什么，以及发给谁")
        #expect(table["%@: %@"] == "%@：%@")
    }

    @Test func formattedCopyKeepsItsArguments() {
        let bundle = Bundle(path: Self.chinese.path)
        #expect(bundle != nil)
        guard let bundle else { return }
        let fresh = bundle.localizedString(forKey: "%d of %d allowed", value: nil, table: nil)
        #expect(String(format: fresh, 2, 3) == "已允许 2 / 3 项")
        let progress = bundle.localizedString(forKey: "Downloading %d%%", value: nil, table: nil)
        #expect(String(format: progress, 68) == "正在下载 68%")
        let allowed = bundle.localizedString(forKey: "%@: allowed", value: nil, table: nil)
        #expect(String(format: allowed, "麦克风") == "麦克风：已允许")
    }

    @Test func privacyPromptsAreTranslatedToo() {
        let bundle = Bundle(path: Self.chinese.path)
        #expect(bundle != nil)
        guard let bundle else { return }
        let microphone = bundle.localizedString(forKey: "NSMicrophoneUsageDescription", value: nil, table: "InfoPlist")
        #expect(microphone.contains("按住通话键"))
        #expect(!microphone.contains("Freefall listens"))
    }

    @Test func noTableLeavesSourceCopyInEnglishForTestsAndCommandLine() {
        // Unit tests do not run inside the app bundle, so the same helper gives
        // the original English key and the existing assertions stay valid.
        #expect(L10n.text("Settings") == "Settings")
        #expect(L10n.format("%d of %d allowed", 2, 3) == "2 of 3 allowed")
    }
}
