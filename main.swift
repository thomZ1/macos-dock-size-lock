import AppKit

func localized(_ english: String, _ chinese: String) -> String {
    Bundle.main.preferredLocalizations.first?.hasPrefix("zh") == true ? chinese : english
}

struct Settings {
    let domain: CFString
    let key = "size-immutable" as CFString

    func locked() throws -> Bool {
        guard CFPreferencesAppSynchronize(domain) else { throw Failure.read }
        guard let value = CFPreferencesCopyAppValue(key, domain) else { return false }
        guard let number = value as? NSNumber else { throw Failure.read }
        return number.boolValue
    }

    func update(_ enabled: Bool) throws {
        guard !CFPreferencesAppValueIsForced(key, domain) else { throw Failure.managed }
        CFPreferencesSetAppValue(key, NSNumber(value: enabled), domain)
        guard CFPreferencesAppSynchronize(domain), try locked() == enabled else { throw Failure.write }
    }
}

enum Failure: LocalizedError {
    case read, managed, write, restart

    var errorDescription: String? {
        switch self {
        case .read:
            return localized("Could not read Dock settings. Try again.", "无法读取 Dock 设置，请稍后重试。")
        case .managed:
            return localized("Your organization manages this setting.", "此设置由设备管理策略控制。")
        case .write:
            return localized("Could not confirm the change. Reopen DockLock to check.", "无法确认设置已保存，请重新打开程序检查。")
        case .restart:
            return localized("Setting saved. Log out and back in to restart the Dock.", "设置已保存，但 Dock 未能重新启动。请注销后重新登录。")
        }
    }
}

func title(locked: Bool) -> String {
    locked ? localized("Dock size is locked", "Dock 大小已锁定")
           : localized("Dock size is unlocked", "Dock 大小未锁定")
}

let settings = Settings(domain: "com.apple.dock" as CFString)
func testSettings() throws {
    let test = Settings(domain: ("io.github.thomZ1.DockLock.test." + UUID().uuidString) as CFString)
    defer {
        CFPreferencesSetAppValue(test.key, nil, test.domain)
        CFPreferencesAppSynchronize(test.domain)
    }
    let initial = try test.locked()
    precondition(!initial)
    for state in [false, true, true, false] {
        try test.update(state)
        let actual = try test.locked()
        precondition(actual == state)
    }
    print("PASS. Current Dock lock:", try settings.locked())
}
if CommandLine.arguments.contains("--test") {
    do { try testSettings() } catch { print(error.localizedDescription); exit(1) }
    exit(0)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
app.activate(ignoringOtherApps: true)
func prompt(_ locked: Bool) -> NSAlert {
    let alert = NSAlert()
    alert.icon = NSImage(systemSymbolName: locked ? "lock.fill" : "lock.open", accessibilityDescription: nil)
    alert.messageText = title(locked: locked)
    let detail = locked
        ? localized("Unlock to resize the Dock by dragging its divider.", "解锁后，可以拖动 Dock 分隔线调整大小。")
        : localized("Lock the current size to prevent accidental resizing when you drag the divider.", "锁定后，拖动分隔线也不会改变当前大小。")
    alert.informativeText = detail + "\n\n" + localized("The Dock will briefly restart.", "更改时 Dock 会短暂消失并自动恢复。")
    alert.addButton(withTitle: locked ? localized("Unlock Size", "解锁大小") : localized("Lock Current Size", "锁定当前大小"))
    alert.addButton(withTitle: localized("Cancel", "取消")).keyEquivalent = "\u{1b}"
    return alert
}
do {
    if CommandLine.arguments.contains("--check-ui") {
        for state in [true, false] {
            let dialog = prompt(state)
            print(dialog.messageText)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { dialog.buttons[1].performClick(nil) }
            precondition(dialog.runModal() == .alertSecondButtonReturn)
        }
        print("UI PASS")
    } else {
        let current = try settings.locked()
        if prompt(current).runModal() == .alertFirstButtonReturn {
            try settings.update(!current)
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
            task.arguments = ["-u", NSUserName(), "Dock"]
            do { try task.run() } catch { throw Failure.restart }
            task.waitUntilExit()
            guard task.terminationStatus == 0 else { throw Failure.restart }
            let done = NSAlert()
            done.messageText = title(locked: !current)
            done.informativeText = current
                ? localized("Drag the divider to resize the Dock.", "现在可以拖动分隔线调整大小。")
                : localized("Open DockLock again to unlock.", "需要调整大小时，再次打开本程序即可解锁。")
            done.runModal()
        }
    }
} catch {
    NSAlert(error: error).runModal()
}
