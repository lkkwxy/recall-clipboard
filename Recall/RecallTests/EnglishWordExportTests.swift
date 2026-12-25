//
//  EnglishWordExportTests.swift
//  RecallTests
//
//  验证英文单词导出：只取文本记录中的英文单词，小写、词形归并去重、只留词典词、黑名单过滤、每行一个。
//

import XCTest
@testable import Recall

final class EnglishWordExportTests: XCTestCase {

    func testExportLowercasesLemmatizesAndDeduplicates() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecallExportTests-\(UUID().uuidString)", isDirectory: true)
        let store = try ClipboardStore(rootURL: root)
        store.saveText("Hello World, hello Swift!", sourceApp: nil, bundleID: nil)
        // zhangsan / qzxvbnm 不在英文词典里，应被过滤。
        store.saveText("使用Swift开发 zhangsan 应用\nqzxvbnm don't", sourceApp: nil, bundleID: nil)
        store.saveText("She liked it, he LIKES running. 他 like 这些 apps", sourceApp: nil, bundleID: nil)
        // 超过 preview 的 120 字上限，确认读的是正文文件。
        store.saveText(String(repeating: "中", count: 200) + " Tail", sourceApp: nil, bundleID: nil)

        let blacklist = root.appendingPathComponent("blacklist.txt")
        try "hello\nabsent\n".write(to: blacklist, atomically: true, encoding: .utf8)

        let out = root.appendingPathComponent("words.txt")
        let count = try store.exportEnglishWords(to: out, blacklistURL: blacklist)

        let lines = try String(contentsOf: out, encoding: .utf8).components(separatedBy: "\n")
        XCTAssertEqual(lines, ["app", "do", "he", "it", "like", "not", "run", "she", "swift", "tail", "world"])
        XCTAssertEqual(count, lines.count)
    }
}
