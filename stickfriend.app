# StickFriend
A Flie That Gives Access To Adobe Animate, Make A Stick Figure

const { app, BrowserWindow, dialog } = require("electron");
const path = require("node:path");

const MINIMUM_MAC_VERSION = "10.15.8";

function compareVersions(current, minimum) {
  const a = current.split(".").map(Number);
  const b = minimum.split(".").map(Number);

  for (let i = 0; i < Math.max(a.length, b.length); i++) {
    const currentPart = a[i] || 0;
    const minimumPart = b[i] || 0;

    if (currentPart > minimumPart) return 1;
    if (currentPart < minimumPart) return -1;
  }

  return 0;
}

let macIsCompatible = false;

function createWindow() {
  const window = new BrowserWindow({
    width: 1200,
    height: 800,
    minWidth: 800,
    minHeight: 600,
    title: "STICK FRIEND",
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false
    }
  });

  window.loadFile(path.join(__dirname, "index.html"));
}

app.whenReady().then(() => {
  // STICK FRIEND Mac Edition only
  if (process.platform !== "darwin") {
    dialog.showErrorBox(
      "Unsupported Computer",
      "This version of STICK FRIEND is for Mac computers."
    );

    app.quit();
    return;
  }

  // Get the actual macOS version
  const macVersion = process.getSystemVersion();

  // Check minimum supported version
  if (compareVersions(macVersion, MINIMUM_MAC_VERSION) < 0) {
    dialog.showErrorBox(
      "STICK FRIEND Update Required",
      "STICK FRIEND requires macOS 10.15.8 or newer.\n\n" +
      "Your current version: " + macVersion
    );

    app.quit();
    return;
  }

  macIsCompatible = true;

  // Compatible Mac: Start STICK FRIEND
  createWindow();
});

app.on("activate", () => {
  if (
    macIsCompatible &&
    BrowserWindow.getAllWindows().length === 0
  ) {
    createWindow();
  }
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") {
    app.quit();
  }
});

import Cocoa

// MARK: - STICK FRIEND SETTINGS

enum BrainMode: String, CaseIterable {
    case noBrain = "No Brain"
    case regular = "Regular"
    case smart = "Smart (local)"
}

enum Personality: String, CaseIterable {
    case friendly = "Friendly"
    case evil = "Evil (playful rival)"
}

enum TextStyle: String, CaseIterable {
    case sentence = "Sentence case"
    case title = "Title Case"
    case uppercase = "ALL CAPS"
    case lowercase = "lowercase"
}

struct BuddyState {
    var name = "Victim"
    var mainColor = NSColor.black
    var powerColor = NSColor.systemOrange
    var outlineColor = NSColor.systemYellow

    var brain = BrainMode.regular
    var personality = Personality.friendly
    var textStyle = TextStyle.sentence

    var powers: Set<String> = []
    var speechEnabled = false
    var paused = false
    var facingLeft = false

    var bubbleText = "Hi! I'm Victim."
    var bubbleExpiry = Date().addingTimeInterval(7)

    var walkingPhase: CGFloat = 0
    var lookX: CGFloat = 0
}

// MARK: - COLOR SUPPORT

extension NSColor {
    convenience init?(hex: String) {
        let clean = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard clean.count == 6,
              let value = UInt64(clean, radix: 16) else {
            return nil
        }

        self.init(
            calibratedRed: CGFloat((value >> 16) & 255) / 255,
            green: CGFloat((value >> 8) & 255) / 255,
            blue: CGFloat(value & 255) / 255,
            alpha: 1
        )
    }

    func toHex() -> String {
        guard let rgb = usingColorSpace(.deviceRGB) else {
            return "#000000"
        }

        return String(
            format: "#%02X%02X%02X",
            Int(rgb.redComponent * 255),
            Int(rgb.greenComponent * 255),
            Int(rgb.blueComponent * 255)
        )
    }
}

// MARK: - APPLICATION

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    private var buddy: BuddyController!

    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {
        NSApp.setActivationPolicy(.regular)

        buddy = BuddyController()
        buddy.start()
    }

    func applicationShouldTerminateAfterLastWindowClosed(
        _ sender: NSApplication
    ) -> Bool {
        return false
    }
}

// MARK: - STICK FIGURE VIEW

class BuddyView: NSView {

    weak var controller: BuddyController?

    override var isFlipped: Bool {
        return true
    }

    override func mouseDown(with event: NSEvent) {
        guard let controller = controller else { return }

        if event.clickCount > 1 {
            controller.flipDirection()
        } else {
            controller.reactToClick()
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        controller?.showContextMenu(event: event, view: self)
    }

    private func drawLine(
        _ start: CGPoint,
        _ end: CGPoint,
        color: NSColor,
        width: CGFloat
    ) {
        let path = NSBezierPath()
        path.lineWidth = width
        path.lineCapStyle = .round
        path.move(to: start)
        path.line(to: end)

        color.setStroke()
        path.stroke()
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        guard let controller = controller else { return }

        let state = controller.state
        let color = state.mainColor

        let centerX: CGFloat = bounds.midX
        let phase = state.walkingPhase

        let swing = sin(phase) * 8
        let oppositeSwing = sin(phase + .pi) * 8

        // POWER EFFECTS

        if state.powers.contains("Glow") {
            let glow = NSBezierPath(
                ovalIn: NSRect(
                    x: centerX - 56,
                    y: 49,
                    width: 112,
                    height: 112
                )
            )

            state.powerColor
                .withAlphaComponent(0.25)
                .setFill()

            glow.fill()
        }

        if state.powers.contains("Shield") {
            let shield = NSBezierPath(
                ovalIn: NSRect(
                    x: centerX - 66,
                    y: 40,
                    width: 132,
                    height: 164
                )
            )

            shield.lineWidth = 3
            state.outlineColor.setStroke()
            shield.stroke()
        }

        if state.powers.contains("Sparkles") {
            let sparkle = NSAttributedString(
                string: "✦      ✧",
                attributes: [
                    .font: NSFont.systemFont(ofSize: 22),
                    .foregroundColor: state.powerColor
                ]
            )

            sparkle.draw(
                at: CGPoint(x: centerX - 44, y: 35)
            )
        }

        // CHARACTER HEAD: HOLLOW RING

        let head = NSBezierPath(
            ovalIn: NSRect(
                x: centerX - 21,
                y: 43,
                width: 42,
                height: 42
            )
        )

        head.lineWidth = 6
        color.setStroke()
        head.stroke()

        // EYES FOLLOW THE POINTER

        let look = state.lookX

        for eyeX in [-7.0, 7.0] {
            let eye = NSBezierPath(
                ovalIn: NSRect(
                    x: centerX + eyeX + look - 2,
                    y: 59,
                    width: 4,
                    height: 4
                )
            )

            color.setFill()
            eye.fill()
        }

        // BODY

        drawLine(
            CGPoint(x: centerX, y: 85),
            CGPoint(x: centerX, y: 158),
            color: color,
            width: 7
        )

        // ARMS

        let wave = state.powers.contains("Wave")

        let rightHandY: CGFloat =
            wave ? 66 : 126 + swing

        drawLine(
            CGPoint(x: centerX, y: 103),
            CGPoint(x: centerX - 28, y: 125 - swing),
            color: color,
            width: 6
        )

        drawLine(
            CGPoint(x: centerX, y: 103),
            CGPoint(x: centerX + 29, y: rightHandY),
            color: color,
            width: 6
        )

        // LEGS

        drawLine(
            CGPoint(x: centerX, y: 158),
            CGPoint(x: centerX - 26 + swing, y: 210),
            color: color,
            width: 6
        )

        drawLine(
            CGPoint(x: centerX, y: 158),
            CGPoint(x: centerX + 27 + oppositeSwing, y: 210),
            color: color,
            width: 6
        )

        // POWER JUMP EFFECT

        if state.powers.contains("Jump") {
            let jumpText = NSAttributedString(
                string: "↑",
                attributes: [
                    .font: NSFont.boldSystemFont(ofSize: 20),
                    .foregroundColor: state.powerColor
                ]
            )

            jumpText.draw(
                at: CGPoint(x: centerX + 36, y: 145)
            )
        }

        // CHARACTER NAME

        let nameAttributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: 13),
            .foregroundColor: color
        ]

        let name = state.name as NSString
        let nameSize = name.size(withAttributes: nameAttributes)

        name.draw(
            at: CGPoint(
                x: centerX - nameSize.width / 2,
                y: 220
            ),
            withAttributes: nameAttributes
        )

        // SPEECH BUBBLE

        if Date() < state.bubbleExpiry,
           !state.bubbleText.isEmpty {

            let message = state.bubbleText
            let limited = message.count > 28
                ? String(message.prefix(27)) + "…"
                : message

            let attributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(
                    ofSize: 11,
                    weight: .medium
                ),
                .foregroundColor: color
            ]

            let string = limited as NSString
            let size = string.size(withAttributes: attributes)

            let bubbleWidth = min(
                max(size.width + 18, 65),
                bounds.width - 8
            )

            let bubble = NSBezierPath(
                roundedRect: NSRect(
                    x: centerX - bubbleWidth / 2,
                    y: 4,
                    width: bubbleWidth,
                    height: 27
                ),
                xRadius: 8,
                yRadius: 8
            )

            NSColor.white.withAlphaComponent(0.96).setFill()
            bubble.fill()

            NSColor.gray.withAlphaComponent(0.3).setStroke()
            bubble.lineWidth = 1
            bubble.stroke()

            string.draw(
                at: CGPoint(
                    x: centerX - size.width / 2,
                    y: 12
                ),
                withAttributes: attributes
            )
        }
    }
}

// MARK: - BUDDY CONTROLLER

class BuddyController: NSObject {

    var state = BuddyState()

    private var panel: NSPanel!
    private var buddyView: BuddyView!
    private var timer: Timer?
    private var speaker: NSSpeechSynthesizer?

    private var velocity = CGPoint(x: 65, y: 22)
    private var lastTick = Date()
    private var nextIdleMessage = Date().addingTimeInterval(8)
    private var nextRandomMove = Date().addingTimeInterval(3)

    // INITIALIZE

    func start() {
        loadSettings()

        let size = NSSize(width: 180, height: 250)

        panel = NSPanel(
            contentRect: NSRect(
                x: 0,
                y: 0,
                width: size.width,
                height: size.height
            ),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = false

        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary
        ]

        panel.isReleasedWhenClosed = false

        buddyView = BuddyView(frame: NSRect(
            origin: .zero,
            size: size
        ))

        buddyView.controller = self
        buddyView.wantsLayer = true

        panel.contentView = buddyView

        moveToCenter()

        panel.orderFrontRegardless()
        NSApp.activate(ignoringOtherApps: true)

        setBubble("Hi! I'm \(state.name).", duration: 7)

        timer = Timer.scheduledTimer(
            timeInterval: 1.0 / 30.0,
            target: self,
            selector: #selector(tick),
            userInfo: nil,
            repeats: true
        )

        RunLoop.main.add(timer!, forMode: .common)
    }

    // MARK: - SAVING SETTINGS

    private func loadSettings() {
        let defaults = UserDefaults.standard

        state.name = defaults.string(forKey: "sf.name") ?? "Victim"

        if let hex = defaults.string(forKey: "sf.color"),
           let color = NSColor(hex: hex) {
            state.mainColor = color
        }

        if let hex = defaults.string(forKey: "sf.powerColor"),
           let color = NSColor(hex: hex) {
            state.powerColor = color
        }

        if let hex = defaults.string(forKey: "sf.outlineColor"),
           let color = NSColor(hex: hex) {
            state.outlineColor = color
        }

        if let raw = defaults.string(forKey: "sf.brain") {
            state.brain = BrainMode(rawValue: raw) ?? .regular
        }

        if let raw = defaults.string(forKey: "sf.personality") {
            state.personality =
                Personality(rawValue: raw) ?? .friendly
        }

        if let raw = defaults.string(forKey: "sf.textStyle") {
            state.textStyle =
                TextStyle(rawValue: raw) ?? .sentence
        }

        state.speechEnabled = defaults.bool(
            forKey: "sf.speechEnabled"
        )

        state.powers = Set(
            defaults.stringArray(forKey: "sf.powers") ?? []
        )
    }

    private func saveSettings() {
        let defaults = UserDefaults.standard

        defaults.set(state.name, forKey: "sf.name")
        defaults.set(state.mainColor.toHex(), forKey: "sf.color")
        defaults.set(state.powerColor.toHex(), forKey: "sf.powerColor")
        defaults.set(state.outlineColor.toHex(), forKey: "sf.outlineColor")

        defaults.set(state.brain.rawValue, forKey: "sf.brain")
        defaults.set(state.personality.rawValue, forKey: "sf.personality")
        defaults.set(state.textStyle.rawValue, forKey: "sf.textStyle")
        defaults.set(state.speechEnabled, forKey: "sf.speechEnabled")
        defaults.set(Array(state.powers), forKey: "sf.powers")
    }

    // MARK: - TEXT FORMATTING

    private func formatText(_ text: String) -> String {
        switch state.textStyle {
        case .sentence:
            let lower = text.lowercased()
            guard let first = lower.first else { return lower }
            return String(first).uppercased() + lower.dropFirst()

        case .title:
            return text.capitalized

        case .uppercase:
            return text.uppercased()

        case .lowercase:
            return text.lowercased()
        }
    }

    private func setBubble(
        _ text: String,
        duration: TimeInterval = 5
    ) {
        state.bubbleText = formatText(text)
        state.bubbleExpiry = Date().addingTimeInterval(duration)

        buddyView?.needsDisplay = true

        // No sound unless the user enables it.
        if state.speechEnabled && state.brain != .noBrain {
            speak(state.bubbleText)
        }
    }

    private func speak(_ text: String) {
        if speaker == nil {
            speaker = NSSpeechSynthesizer(
                voice: NSSpeechSynthesizer.defaultVoice
            )
        }

        speaker?.startSpeaking(text)
    }

    // MARK: - CHAT

    private func createReply(_ input: String) -> String {
        let words = input.lowercased()

        switch state.brain {

        case .noBrain:
            let randomStrings = [
                "blorp",
                "qwep",
                "aaazzz",
                "hmmq",
                "brrrp"
            ]

            return randomStrings[
                Int.random(in: 0..<randomStrings.count)
            ]

        case .regular:
            if words.contains("hello") || words.contains("hi") {
                return "Hello! I'm \(state.name)."
            }

            if words.contains("name") {
                return "My name is \(state.name)."
            }

            if words.contains("walk") {
                return "Let's go for a walk!"
            }

            if words.contains("power") {
                if state.powers.isEmpty {
                    return "I haven't learned a power yet."
                }

                return "I know \(state.powers.sorted().joined(separator: ", "))."
            }

            return "Okay! I'm ready to explore."

        case .smart:
            if words.contains("hello") || words.contains("hi") {
                return "Hello! What would you like to explore?"
            }

            if words.contains("name") {
                return "I'm \(state.name). Nice to meet you!"
            }

            if words.contains("dodge") || words.contains("cursor") {
                return "I can dodge your pointer using my local Smart behavior."
            }

            if words.contains("power") {
                return state.powers.isEmpty
                    ? "Choose a power for me in my settings."
                    : "My active powers are \(state.powers.sorted().joined(separator: ", "))."
            }

            if words.contains("what can you do") {
                return "I can walk, react, dodge the pointer, and use my enabled powers."
            }

            return "I heard you. Let's explore together."
        }
    }

    @objc func talkToBuddy() {
        let alert = NSAlert()
        alert.messageText = "Text / Speech with \(state.name)"
        alert.informativeText =
            "Write a message to your Stick Friend."

        let field = NSTextField(
            frame: NSRect(x: 0, y: 0, width: 260, height: 26)
        )

        field.placeholderString = "Say something..."
        alert.accessoryView = field

        alert.addButton(withTitle: "Send")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        if alert.runModal() == .alertFirstButtonReturn {
            let input = field.stringValue.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            guard !input.isEmpty else { return }

            let reply = createReply(input)
            setBubble(reply, duration: 8)
        }
    }

    // MARK: - CONTEXT MENU

    func showContextMenu(event: NSEvent, view: NSView) {
        let menu = NSMenu()

        addItem(menu, "Inspect / Settings...", #selector(inspect))
        addItem(menu, "Rename Character...", #selector(rename))
        addItem(menu, "Text / Speech with it...", #selector(talkToBuddy))

        menu.addItem(NSMenuItem.separator())

        addSubmenu(
            menu,
            title: "Brain Settings",
            options: BrainMode.allCases.map { $0.rawValue },
            selector: #selector(setBrain(_:)),
            current: state.brain.rawValue
        )

        addSubmenu(
            menu,
            title: "Personality",
            options: Personality.allCases.map { $0.rawValue },
            selector: #selector(setPersonality(_:)),
            current: state.personality.rawValue
        )

        addSubmenu(
            menu,
            title: "Text Formatting",
            options: TextStyle.allCases.map { $0.rawValue },
            selector: #selector(setTextStyle(_:)),
            current: state.textStyle.rawValue
        )

        let voice = NSMenuItem(
            title: state.speechEnabled
                ? "Disable Spoken Voice"
                : "Enable Spoken Voice",
            action: #selector(toggleSpeech),
            keyEquivalent: ""
        )

        voice.target = self
        menu.addItem(voice)

        menu.addItem(NSMenuItem.separator())

        addSubmenu(
            menu,
            title: "Powers",
            options: [
                "Speed",
                "Jump",
                "Glow",
                "Shield",
                "Sparkles",
                "Wave"
            ],
            selector: #selector(togglePower(_:)),
            current: nil,
            checkedOptions: state.powers
        )

        addItem(menu, "Choose Main RGB Color...", #selector(changeMainColor))
        addItem(menu, "Choose Power Color...", #selector(changePowerColor))
        addItem(menu, "Choose Power Outline Color...", #selector(changeOutlineColor))

        menu.addItem(NSMenuItem.separator())

        addItem(menu, "Open a Mac App You Choose...", #selector(openChosenApp))
        addItem(menu, "Pause / Resume Walking", #selector(togglePause))
        addItem(menu, "Flip Direction", #selector(flipDirection))
        addItem(menu, "Bring Victim Back to Center", #selector(moveToCenter))
        addItem(menu, "Quit STICK FRIEND", #selector(quitApp))

        NSMenu.popUpContextMenu(menu, with: event, for: view)
    }

    private func addItem(
        _ menu: NSMenu,
        _ title: String,
        _ action: Selector
    ) {
        let item = NSMenuItem(
            title: title,
            action: action,
            keyEquivalent: ""
        )

        item.target = self
        menu.addItem(item)
    }

    private func addSubmenu(
        _ menu: NSMenu,
        title: String,
        options: [String],
        selector: Selector,
        current: String?,
        checkedOptions: Set<String> = []
    ) {
        let root = NSMenuItem(
            title: title,
            action: nil,
            keyEquivalent: ""
        )

        let submenu = NSMenu(title: title)

        for option in options {
            let item = NSMenuItem(
                title: option,
                action: selector,
                keyEquivalent: ""
            )

            item.target = self
            item.representedObject = option

            if current == option || checkedOptions.contains(option) {
                item.state = .on
            }

            submenu.addItem(item)
        }

        root.submenu = submenu
        menu.addItem(root)
    }

    // MARK: - SETTINGS ACTIONS

    @objc private func inspect() {
        let alert = NSAlert()

        alert.messageText = "STICK FRIEND Settings"

        alert.informativeText = """
        Name: \(state.name)
        Brain: \(state.brain.rawValue)
        Personality: \(state.personality.rawValue)
        Text style: \(state.textStyle.rawValue)
        Voice: \(state.speechEnabled ? "Enabled" : "Disabled")
        Powers: \(state.powers.sorted().joined(separator: ", "))
        """

        alert.addButton(withTitle: "OK")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    @objc private func rename() {
        let alert = NSAlert()
        alert.messageText = "Rename Stick Friend"

        let field = NSTextField(
            frame: NSRect(x: 0, y: 0, width: 240, height: 26)
        )

        field.stringValue = state.name
        alert.accessoryView = field

        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        if alert.runModal() == .alertFirstButtonReturn {
            let newName = field.stringValue.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            if !newName.isEmpty {
                state.name = String(newName.prefix(30))
                saveSettings()
                setBubble("My name is \(state.name).")
            }
        }
    }

    @objc private func setBrain(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String,
              let brain = BrainMode(rawValue: raw) else {
            return
        }

        state.brain = brain
        saveSettings()

        switch brain {
        case .noBrain:
            setBubble("hmmq blorp")

        case .regular:
            setBubble("I'm ready to explore!")

        case .smart:
            setBubble("Smart local behavior enabled.")
        }
    }

    @objc private func setPersonality(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String,
              let personality = Personality(rawValue: raw) else {
            return
        }

        state.personality = personality
        saveSettings()

        setBubble(
            personality == .friendly
                ? "Hello! Let's be friends."
                : "Heh. Catch me if you can!"
        )
    }

    @objc private func setTextStyle(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String,
              let style = TextStyle(rawValue: raw) else {
            return
        }

        state.textStyle = style
        saveSettings()
        setBubble("This is my new text style.")
    }

    @objc private func toggleSpeech() {
        state.speechEnabled.toggle()
        saveSettings()

        if state.speechEnabled {
            setBubble("Spoken voice is enabled.")
        } else {
            speaker?.stopSpeaking()
            setBubble("Text-only mode is enabled.")
        }
    }

    @objc private func togglePower(_ item: NSMenuItem) {
        guard let power = item.representedObject as? String else {
            return
        }

        if state.powers.contains(power) {
            state.powers.remove(power)
            setBubble("\(power) power disabled.")
        } else {
            state.powers.insert(power)
            setBubble("\(power) power enabled!")
        }

        saveSettings()
        buddyView.needsDisplay = true
    }

    // MARK: - RGB COLOR PICKERS

    private func requestColor(
        title: String,
        currentColor: NSColor
    ) -> NSColor? {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText =
            "Choose a color using the macOS color picker."

        let well = NSColorWell(
            frame: NSRect(x: 0, y: 0, width: 230, height: 42)
        )

        well.color = currentColor
        alert.accessoryView = well

        alert.addButton(withTitle: "Save Color")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        if alert.runModal() == .alertFirstButtonReturn {
            return well.color
        }

        return nil
    }

    @objc private func changeMainColor() {
        guard let color = requestColor(
            title: "Character Main Color",
            currentColor: state.mainColor
        ) else { return }

        state.mainColor = color
        saveSettings()
        buddyView.needsDisplay = true
        setBubble("My main color changed!")
    }

    @objc private func changePowerColor() {
        guard let color = requestColor(
            title: "Power Main Color",
            currentColor: state.powerColor
        ) else { return }

        state.powerColor = color
        saveSettings()
        buddyView.needsDisplay = true
    }

    @objc private func changeOutlineColor() {
        guard let color = requestColor(
            title: "Power Outline Color",
            currentColor: state.outlineColor
        ) else { return }

        state.outlineColor = color
        saveSettings()
        buddyView.needsDisplay = true
    }

    // MARK: - OPEN AN APP

    @objc private func openChosenApp() {
        let picker = NSOpenPanel()

        picker.title = "Choose a Mac application"
        picker.message = """
        Choose an application to open.
        STICK FRIEND will launch only the application you select.
        It will not type or control that application.
        """

        picker.prompt = "Open App"
        picker.canChooseFiles = false
        picker.canChooseDirectories = true
        picker.treatsFilePackagesAsDirectories = false
        picker.allowedFileTypes = ["app"]

        NSApp.activate(ignoringOtherApps: true)

        guard picker.runModal() == .OK,
              let url = picker.url else {
            return
        }

        let opened = NSWorkspace.shared.open(url)

        if opened {
            setBubble("Opening \(url.deletingPathExtension().lastPathComponent).")
        } else {
            setBubble("I couldn't open that application.")
        }
    }

    // MARK: - MOVEMENT CONTROLS

    @objc func reactToClick() {
        state.walkingPhase += .pi
        setBubble("Hello! I'm \(state.name).")
    }

    @objc func flipDirection() {
        state.facingLeft.toggle()
        velocity.x = -velocity.x
        buddyView.needsDisplay = true
    }

    @objc func togglePause() {
        state.paused.toggle()

        setBubble(
            state.paused
                ? "I'm resting."
                : "Let's keep walking!"
        )
    }

    @objc func moveToCenter() {
        guard let screen = NSScreen.main else { return }

        let area = screen.visibleFrame

        let x = area.midX - panel.frame.width / 2
        let y = area.midY - panel.frame.height / 2

        panel.setFrameOrigin(NSPoint(x: x, y: y))
        panel.orderFrontRegardless()
        setBubble("I'm back!")
    }

    @objc private func quitApp() {
        speaker?.stopSpeaking()
        timer?.invalidate()
        NSApp.terminate(nil)
    }

    // MARK: - WALKING AND SMART BEHAVIOR

    @objc private func tick() {
        guard panel != nil else { return }

        let now = Date()
        let delta = min(
            now.timeIntervalSince(lastTick),
            0.06
        )

        lastTick = now

        state.walkingPhase += CGFloat(delta) * 9

        if Date() >= state.bubbleExpiry {
            state.bubbleText = ""
        }

        // No Brain: occasional random letters.

        if state.brain == .noBrain,
           now >= nextIdleMessage {

            let nonsense = [
                "blorp",
                "qwep",
                "aaazzz",
                "hmmq",
                "brrrp"
            ]

            let word = nonsense.randomElement() ?? "blorp"
            setBubble(word, duration: 3)

            nextIdleMessage = now.addingTimeInterval(
                Double.random(in: 5...10)
            )
        }

        if state.brain == .noBrain,
           now >= nextRandomMove {
            velocity = CGPoint(
                x: CGFloat.random(in: -75...75),
                y: CGFloat.random(in: -35...35)
            )

            nextRandomMove = now.addingTimeInterval(
                Double.random(in: 2...5)
            )
        }

        if !state.paused {
            moveBuddy(delta: delta)
        }

        buddyView.needsDisplay = true
    }

    private func moveBuddy(delta: TimeInterval) {
        let center = CGPoint(
            x: panel.frame.midX,
            y: panel.frame.midY
        )

        let currentScreen =
            NSScreen.screens.first {
                $0.frame.contains(center)
            } ?? NSScreen.main

        guard let screen = currentScreen else { return }

        let area = screen.visibleFrame
        let mouse = NSEvent.mouseLocation

        let dx = mouse.x - center.x
        let dy = mouse.y - center.y
        let distance = hypot(dx, dy)

        let baseSpeed: CGFloat =
            state.powers.contains("Speed") ? 115 : 65

        // Smart local brain reacts to the mouse pointer.
        // Friendly characters move away.
        // Evil characters playfully approach, then keep distance.
        // Neither personality clicks, hides, or changes the real pointer.

        if state.brain == .smart && distance < 185 {
            let signX: CGFloat = dx >= 0 ? 1 : -1
            let signY: CGFloat = dy >= 0 ? 1 : -1

            if state.personality == .friendly {
                velocity.x = -signX * baseSpeed
                velocity.y = -signY * baseSpeed * 0.55
            } else {
                if distance > 105 {
                    velocity.x = signX * baseSpeed
                    velocity.y = signY * baseSpeed * 0.55
                } else {
                    velocity.x = -signX * baseSpeed
                    velocity.y = -signY * baseSpeed * 0.55
                }
            }
        }

        state.lookX = max(-3, min(3, dx / 35))

        var newX =
            panel.frame.origin.x +
            velocity.x * CGFloat(delta)

        var newY =
            panel.frame.origin.y +
            velocity.y * CGFloat(delta)

        let minX = area.minX
        let maxX = area.maxX - panel.frame.width
        let minY = area.minY
        let maxY = area.maxY - panel.frame.height

        if newX < minX {
            newX = minX
            velocity.x = abs(velocity.x)
        }

        if newX > maxX {
            newX = maxX
            velocity.x = -abs(velocity.x)
        }

        if newY < minY {
            newY = minY
            velocity.y = abs(velocity.y)
        }

        if newY > maxY {
            newY = maxY
            velocity.y = -abs(velocity.y)
        }

        if abs(velocity.x) > 1 {
            state.facingLeft = velocity.x < 0
        }

        panel.setFrameOrigin(
            NSPoint(x: newX, y: newY)
        )
    }
}
