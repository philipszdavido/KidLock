import Cocoa
import SwiftUI
import ServiceManagement
import ApplicationServices

struct Shortcut { let label: String; let key: Int64 }
let shortcuts = [Shortcut(label: "⌃⌥⌘L", key: 37),
                 Shortcut(label: "⌃⌥⌘K", key: 40),
                 Shortcut(label: "⌃⌥⌘P", key: 35)]

// MARK: Settings

final class Model: ObservableObject {
    private let store = UserDefaults.standard
    @Published var word: String { didSet { store.set(word, forKey: "word") } }
    @Published var shortcut: Int { didSet { store.set(shortcut, forKey: "shortcut") } }
    @Published var blockPointer: Bool { didSet { store.set(blockPointer, forKey: "pointer") } }
    @Published var keepAwake: Bool { didSet { store.set(keepAwake, forKey: "awake") } }
    @Published var sounds: Bool { didSet { store.set(sounds, forKey: "sounds") } }
    @Published var trusted = AXIsProcessTrusted()
    @Published var tab = 0

    init() {
        store.register(defaults: ["word": "unlock", "pointer": true, "awake": true, "sounds": true])
        word = store.string(forKey: "word") ?? "unlock"
        shortcut = min(max(store.integer(forKey: "shortcut"), 0), shortcuts.count - 1)
        blockPointer = store.bool(forKey: "pointer")
        keepAwake = store.bool(forKey: "awake")
        sounds = store.bool(forKey: "sounds")
    }

    // Words shorter than 4 characters are too easy to hit by accident.
    var unlockWord: String {
        let clean = word.lowercased().filter { $0.isLetter || $0.isNumber }
        return clean.count >= 4 ? clean : "unlock"
    }
    var shortcutLabel: String { shortcuts[shortcut].label }

    var openAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue { try SMAppService.mainApp.register() }
                else { try SMAppService.mainApp.unregister() }
            } catch { NSLog("Login item: \(error)") }
            objectWillChange.send()
        }
    }
}

// MARK: Window

struct MainView: View {
    @ObservedObject var model: Model

    var body: some View {
        TabView(selection: $model.tab) {
            settings.tabItem { Text("Settings") }.tag(0)
            guide.tabItem { Text("Guide") }.tag(1)
            about.tabItem { Text("About") }.tag(2)
        }
        .padding(20)
        .frame(width: 500, height: 520)
    }

    var settings: some View {
        Form {
            if !model.trusted {
                Text("KidLock needs Accessibility access before it can lock.").foregroundColor(.red)
                Button("Open Accessibility settings") {
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                }
            }
            Picker("Lock shortcut", selection: $model.shortcut) {
                ForEach(shortcuts.indices, id: \.self) { Text(shortcuts[$0].label).tag($0) }
            }
            TextField("Unlock word", text: $model.word)
            Text("At least 4 letters or numbers. Current word: \(model.unlockWord)")
                .font(.caption).foregroundColor(.secondary)
            Divider()
            Toggle("Block trackpad and mouse", isOn: $model.blockPointer)
            Toggle("Keep screen awake while locked", isOn: $model.keepAwake)
            Toggle("Play sounds", isOn: $model.sounds)
            Toggle("Open at login", isOn: Binding(get: { model.openAtLogin },
                                                  set: { model.openAtLogin = $0 }))
        }
    }

    var guide: some View {
        let letter = String(model.shortcutLabel.last!)
        let word = model.unlockWord
        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("KidLock lets your child watch a video without pausing, closing or changing it by pressing keys.")

                heading("Before the first use")
                step("1", "Your Mac will ask you to allow KidLock. Open System Settings, choose Privacy & Security, then Accessibility, and switch KidLock on. You only need to do this when you first set it up.")
                step("2", "Try locking and unlocking once on your own, so you feel confident.")

                heading("Locking")
                step("1", "Start the video and make it fill the screen.")
                step("2", "Hold down the three keys Control, Option and Command (near the space bar), then tap the letter \(letter). Let go of all of them.")
                step("3", "The padlock at the top of the screen closes\(model.sounds ? " and you hear a short sound" : ""). The top bar may be hidden while the video fills the screen. The keyboard is now locked.")

                heading("Unlocking")
                step("1", "Type the word \(word) on the keyboard. Nothing appears on the screen as you type, and you do not need to press Return.")
                step("2", "The padlock opens\(model.sounds ? " and you hear a sound" : ""). If nothing happens, wait a few seconds and type the word again.")

                Divider()
                heading("What it can\u{2019}t lock")
                limit("The power button (Touch ID)", "This is the button at the top right of the keyboard. Pressing it can turn the screen off or ask for your password, and holding it down switches the Mac off. Keep your child\u{2019}s hands away from it.")
                limit("The lid", "Closing the laptop puts the Mac to sleep and stops the video. Watch for little fingers near the hinge and edges.")
                limit("Some trackpad swipes", "The trackpad is the flat area below the keyboard. Sliding several fingers across it may still move to another screen and hide the video.\(model.blockPointer ? "" : " Trackpad blocking is currently off in Settings, so taps and clicks will work too.")")
                limit("Headphones and other devices", "Buttons on wireless headphones, or controls on a nearby phone or watch, may still pause or change the video.")
                limit("Password boxes", "If your Mac is asking for a password, key presses may get through and your unlock word may not work. Close any password box before you lock.")
                limit("Things that happen on their own", "Calls, messages, update notices, a low battery, adverts or the next video starting can still interrupt. Plug in the charger and turn on Do Not Disturb first.")
                limit("Spills, drops and cables", "KidLock only ignores key presses and clicks. It cannot protect the Mac from drinks, knocks or a pulled cable.")

                heading("If you cannot unlock")
                Text("Hold the power button down until the screen goes black, wait a few seconds, then press it again. The keyboard will work normally. Any unsaved work may be lost.")
                Text("KidLock is a helper, not a babysitter. Please stay nearby while your child is using the Mac.")
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
    }

    func heading(_ text: String) -> some View {
        Text(text).font(.headline)
    }

    func step(_ number: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(number + ".").foregroundColor(.secondary)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
    }

    func limit(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).fontWeight(.semibold)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
    }

    var about: some View {
        VStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 96, height: 96)
            Text("KidLock").font(.title2.bold())
            Text("Version 1.2").foregroundColor(.secondary)
            Text("Nnamdi Chidume")
            Link("kurtwanger40@gmail.com", destination: URL(string: "mailto:kurtwanger40@gmail.com")!)
            Link("github.com/philipszdavido", destination: URL(string: "https://github.com/philipszdavido/")!)
        }
    }
}

// MARK: Menu bar icon (drawn, template image)

func lockIcon(open: Bool) -> NSImage {
    let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
        NSColor.black.set()
        let shackle = NSBezierPath()
        shackle.lineWidth = 1.6
        let lift: CGFloat = open ? 2 : 0
        shackle.move(to: NSPoint(x: 5.5, y: 9 + lift))
        shackle.line(to: NSPoint(x: 5.5, y: 11.5 + lift))
        shackle.appendArc(withCenter: NSPoint(x: 9, y: 11.5 + lift), radius: 3.5,
                          startAngle: 180, endAngle: 0, clockwise: true)
        shackle.line(to: NSPoint(x: 12.5, y: open ? 11.5 : 9))
        shackle.stroke()
        NSBezierPath(roundedRect: NSRect(x: 3.5, y: 1.5, width: 11, height: 8),
                     xRadius: 2, yRadius: 2).fill()
        return true
    }
    image.isTemplate = true
    return image
}

// MARK: App

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let model = Model()
    var statusItem: NSStatusItem!
    var window: NSWindow?
    var tap: CFMachPort?
    var locked = false
    var typed = ""
    var lastKey = Date()
    var awake: NSObjectProtocol?

    func applicationDidFinishLaunching(_ note: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = lockIcon(open: true)
        statusItem.button?.appearsDisabled = true
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if AXIsProcessTrusted() && self.startTap() { timer.invalidate() }
        }
        if !UserDefaults.standard.bool(forKey: "seenGuide") {
            UserDefaults.standard.set(true, forKey: "seenGuide")
            show(tab: 1)
        }
    }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
        show(tab: 0)
        return true
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.addItem(withTitle: "Lock  (\(model.shortcutLabel))", action: #selector(lock), keyEquivalent: "")
        menu.addItem(withTitle: "Unlock: type \(model.unlockWord)", action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        menu.addItem(withTitle: "Guide", action: #selector(openGuide), keyEquivalent: "")
        menu.addItem(withTitle: "About KidLock", action: #selector(openAbout), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit KidLock", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    @objc func openSettings() { show(tab: 0) }
    @objc func openGuide() { show(tab: 1) }
    @objc func openAbout() { show(tab: 2) }

    func show(tab: Int) {
        model.tab = tab
        if window == nil {
            let w = NSWindow(contentViewController: NSHostingController(rootView: MainView(model: model)))
            w.title = "KidLock"
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func startTap() -> Bool {
        guard let port = CGEvent.tapCreate(
            tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: CGEventMask.max,
            callback: { _, type, event, info in
                let app = Unmanaged<AppDelegate>.fromOpaque(info!).takeUnretainedValue()
                return app.handle(type, event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }
        tap = port
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        statusItem.button?.appearsDisabled = false
        model.trusted = true
        return true
    }

    func handle(_ type: CGEventType, _ event: CGEvent) -> Unmanaged<CGEvent>? {
        let pass = Unmanaged.passUnretained(event)
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return pass
        }
        let mods: CGEventFlags = [.maskControl, .maskAlternate, .maskCommand, .maskShift, .maskSecondaryFn]

        if !locked {
            if type == .keyDown &&
                event.getIntegerValueField(.keyboardEventKeycode) == shortcuts[model.shortcut].key &&
                event.flags.intersection(mods) == [.maskControl, .maskAlternate, .maskCommand] {
                lock()
                return nil
            }
            return pass
        }

        // Mouse, scroll, tablet and gesture events
        let pointer: Set<UInt32> = [1, 2, 3, 4, 5, 6, 7, 22, 23, 24, 25, 26, 27, 29, 30, 31, 32]
        if !model.blockPointer && pointer.contains(type.rawValue) { return pass }
        if type == .flagsChanged && event.flags.intersection(mods).isEmpty { return pass }

        if type == .keyDown && event.getIntegerValueField(.keyboardEventAutorepeat) == 0 {
            var length = 0
            var chars = [UniChar](repeating: 0, count: 4)
            event.keyboardGetUnicodeString(maxStringLength: 4, actualStringLength: &length, unicodeString: &chars)
            if Date().timeIntervalSince(lastKey) > 3 { typed = "" }
            lastKey = Date()
            typed += String(utf16CodeUnits: chars, count: length).lowercased()
            typed = String(typed.suffix(model.unlockWord.count))
            if typed == model.unlockWord { unlock() }
        }
        return nil
    }

    @objc func lock() {
        guard tap != nil, !locked else { return }
        locked = true
        typed = ""
        statusItem.button?.image = lockIcon(open: false)
        if model.blockPointer { CGAssociateMouseAndMouseCursorPosition(0) }
        if model.keepAwake {
            awake = ProcessInfo.processInfo.beginActivity(
                options: [.idleDisplaySleepDisabled, .idleSystemSleepDisabled],
                reason: "Video playing while keyboard is locked")
        }
        if model.sounds { NSSound(named: "Tink")?.play() }
    }

    func unlock() {
        locked = false
        statusItem.button?.image = lockIcon(open: true)
        CGAssociateMouseAndMouseCursorPosition(1)
        if let token = awake { ProcessInfo.processInfo.endActivity(token) }
        awake = nil
        if model.sounds { NSSound(named: "Glass")?.play() }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
