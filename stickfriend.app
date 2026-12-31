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
import AVFoundation

// ========================================
// STICK FRIEND 2.0
// Mac Desktop Companion
// Minimum target: macOS 10.15
// ========================================

enum BrainMode: String, CaseIterable {
    case none = "No Brain"
    case regular = "Regular"
    case smart = "Smart (Local)"
}

enum Personality: String, CaseIterable {
    case friendly = "Friendly"
    case evil = "Evil (Playful)"
}

enum TextStyle: String, CaseIterable {
    case sentence = "Sentence Case"
    case title = "Every Word Capitalized"
    case upper = "ALL CAPS"
    case lower = "lowercase"
}

// ========================================
// COLOR UTILITIES
// ========================================

extension NSColor {

    func hexValue() -> String {
        let color = usingColorSpace(.deviceRGB) ?? .black

        return String(
            format: "#%02X%02X%02X",
            Int(color.redComponent * 255),
            Int(color.greenComponent * 255),
            Int(color.blueComponent * 255)
        )
    }

    static func fromHex(_ hex: String) -> NSColor? {
        let clean = hex.replacingOccurrences(
            of: "#",
            with: ""
        )

        guard clean.count == 6,
              let value = UInt64(clean, radix: 16) else {
            return nil
        }

        return NSColor(
            calibratedRed: CGFloat((value >> 16) & 255) / 255,
            green: CGFloat((value >> 8) & 255) / 255,
            blue: CGFloat(value & 255) / 255,
            alpha: 1
        )
    }
}

// ========================================
// APPLICATION CONTROLLER
// ========================================

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {

    var panel: NSPanel!
    var figureView: StickFigureView!
    var timer: Timer?

    var characterName = "Victim"

    var mainColor = NSColor.black
    var powerColor = NSColor.orange
    var outlineColor = NSColor.yellow

    var brain = BrainMode.regular
    var personality = Personality.friendly
    var textStyle = TextStyle.sentence

    var powers = Set<String>()

    var voiceEnabled = false
    var paused = false
    var facingLeft = false

    var bubble = "Hi! I'm Victim."
    var bubbleExpiry = Date().addingTimeInterval(7)

    var walkingPhase: CGFloat = 0
    var eyeDirection: CGFloat = 0

    var velocity = CGPoint(x: 65, y: 0)

    var previousTime = Date()
    var nextRandomMove = Date().addingTimeInterval(3)

    let synthesizer = AVSpeechSynthesizer()

    // ====================================
    // START APPLICATION
    // ====================================

    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {
        NSApp.setActivationPolicy(.regular)

        loadSettings()

        let os = ProcessInfo.processInfo.operatingSystemVersion

        let compatible =
            os.majorVersion > 10 ||
            (os.majorVersion == 10 && os.minorVersion > 15) ||
            (os.majorVersion == 10 &&
             os.minorVersion == 15 &&
             os.patchVersion >= 8)

        if !compatible {
            showError(
                "STICK FRIEND requires macOS 10.15.8 or newer."
            )
            NSApp.terminate(nil)
            return
        }

        createCharacter()

        setBubble("Hi! I'm \(characterName).", duration: 8)

        timer = Timer.scheduledTimer(
            timeInterval: 1.0 / 30.0,
            target: self,
            selector: #selector(updateCharacter),
            userInfo: nil,
            repeats: true
        )

        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(
        _ sender: NSApplication
    ) -> Bool {
        return false
    }

    func showError(_ text: String) {
        let alert = NSAlert()
        alert.messageText = "STICK FRIEND"
        alert.informativeText = text
        alert.runModal()
    }

    // ====================================
    // CREATE DESKTOP CHARACTER
    // ====================================

    func createCharacter() {

        let size = CGSize(width: 170, height: 250)

        let screen = NSScreen.main?.visibleFrame ??
            CGRect(x: 0, y: 0, width: 1200, height: 800)

        panel = NSPanel(
            contentRect: CGRect(
                x: screen.midX - size.width / 2,
                y: screen.minY + 60,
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
        panel.isMovableByWindowBackground = false
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false

        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary
        ]

        figureView = StickFigureView(
            frame: CGRect(
                origin: .zero,
                size: size
            )
        )

        figureView.owner = self

        panel.contentView = figureView

        panel.orderFrontRegardless()
    }

    // ====================================
    // SAVE AND RESTORE CHARACTER SETTINGS
    // ====================================

    func loadSettings() {

        let defaults = UserDefaults.standard

        characterName = defaults.string(
            forKey: "sf.name"
        ) ?? "Victim"

        if let value = defaults.string(forKey: "sf.color"),
           let color = NSColor.fromHex(value) {
            mainColor = color
        }

        if let value = defaults.string(forKey: "sf.powerColor"),
           let color = NSColor.fromHex(value) {
            powerColor = color
        }

        if let value = defaults.string(forKey: "sf.outlineColor"),
           let color = NSColor.fromHex(value) {
            outlineColor = color
        }

        if let value = defaults.string(forKey: "sf.brain") {
            brain = BrainMode(rawValue: value) ?? .regular
        }

        if let value = defaults.string(forKey: "sf.personality") {
            personality =
                Personality(rawValue: value) ?? .friendly
        }

        if let value = defaults.string(forKey: "sf.textStyle") {
            textStyle =
                TextStyle(rawValue: value) ?? .sentence
        }

        voiceEnabled = defaults.bool(forKey: "sf.voice")

        powers = Set(
            defaults.stringArray(forKey: "sf.powers") ?? []
        )
    }

    func saveSettings() {

        let defaults = UserDefaults.standard

        defaults.set(characterName, forKey: "sf.name")
        defaults.set(mainColor.hexValue(), forKey: "sf.color")
        defaults.set(powerColor.hexValue(), forKey: "sf.powerColor")
        defaults.set(outlineColor.hexValue(), forKey: "sf.outlineColor")

        defaults.set(brain.rawValue, forKey: "sf.brain")
        defaults.set(personality.rawValue, forKey: "sf.personality")
        defaults.set(textStyle.rawValue, forKey: "sf.textStyle")

        defaults.set(voiceEnabled, forKey: "sf.voice")
        defaults.set(Array(powers), forKey: "sf.powers")
    }

    // ====================================
    // TEXT FORMATTING
    // ====================================

    func formatText(_ text: String) -> String {

        switch textStyle {

        case .sentence:
            let lower = text.lowercased()

            guard let first = lower.first else {
                return lower
            }

            return String(first).uppercased() +
                lower.dropFirst()

        case .title:
            return text.lowercased().capitalized

        case .upper:
            return text.uppercased()

        case .lower:
            return text.lowercased()
        }
    }

    func setBubble(
        _ text: String,
        duration: Double = 5
    ) {

        bubble = String(formatText(text).prefix(32))

        bubbleExpiry = Date().addingTimeInterval(duration)

        figureView?.needsDisplay = true

        if voiceEnabled && brain != .none {
            let utterance = AVSpeechUtterance(
                string: bubble
            )

            synthesizer.speak(utterance)
        }
    }

    // ====================================
    // CHARACTER BRAIN
    // ====================================

    func reply(to input: String) -> String {

        let words = input.lowercased()

        switch brain {

        case .none:

            return [
                "blorp",
                "qwep",
                "aaaaz",
                "hmmq",
                "brrrp"
            ].randomElement()!

        case .regular:

            if words.contains("hello") ||
               words.contains("hi") {
                return "Hello! I'm \(characterName)."
            }

            if words.contains("name") {
                return "My name is \(characterName)."
            }

            if words.contains("power") {
                return powers.isEmpty
                    ? "I don't have any powers yet."
                    : "I have \(powers.sorted().joined(separator: ", "))."
            }

            return "Okay! I'm ready to explore."

        case .smart:

            if words.contains("hello") ||
               words.contains("hi") {
                return "Hello! What shall we explore?"
            }

            if words.contains("name") {
                return "I'm \(characterName). Nice to meet you!"
            }

            if words.contains("dodge") ||
               words.contains("cursor") {
                return "Watch me dodge the pointer!"
            }

            if words.contains("power") {
                return "My powers are \(powers.sorted().joined(separator: ", "))."
            }

            return "I heard you. Let's explore together."
        }
    }

    // ====================================
    // TEXT / SPEECH
    // ====================================

    @objc func chatWithCharacter() {

        let alert = NSAlert()

        alert.messageText =
            "Text / Speech with \(characterName)"

        alert.informativeText =
            "Write something to your Stick Friend."

        let input = NSTextField(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 260,
                height: 26
            )
        )

        input.placeholderString = "Say something..."

        alert.accessoryView = input

        alert.addButton(withTitle: "Send")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        if alert.runModal() == .alertFirstButtonReturn {

            let text = input.stringValue.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            if !text.isEmpty {
                setBubble(reply(to: text), duration: 8)
            }
        }
    }

    // ====================================
    // RIGHT CLICK SETTINGS MENU
    // ====================================

    func addAction(
        _ menu: NSMenu,
        _ title: String,
        _ selector: Selector
    ) {

        let item = NSMenuItem(
            title: title,
            action: selector,
            keyEquivalent: ""
        )

        item.target = self
        menu.addItem(item)
    }

    func addSubmenu(
        _ menu: NSMenu,
        title: String,
        options: [String],
        selector: Selector,
        selected: String? = nil,
        checked: Set<String> = []
    ) {

        let parent = NSMenuItem(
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

            if selected == option ||
                checked.contains(option) {
                item.state = .on
            }

            submenu.addItem(item)
        }

        parent.submenu = submenu
        menu.addItem(parent)
    }

    func showMenu(
        _ event: NSEvent,
        view: NSView
    ) {

        let menu = NSMenu()

        addAction(
            menu,
            "Inspect / Settings...",
            #selector(inspectCharacter)
        )

        addAction(
            menu,
            "Rename Character...",
            #selector(renameCharacter)
        )

        addAction(
            menu,
            "Text / Speech with it...",
            #selector(chatWithCharacter)
        )

        menu.addItem(NSMenuItem.separator())

        addSubmenu(
            menu,
            title: "Brain Settings",
            options: BrainMode.allCases.map { $0.rawValue },
            selector: #selector(changeBrain(_:)),
            selected: brain.rawValue
        )

        addSubmenu(
            menu,
            title: "Personality",
            options: Personality.allCases.map { $0.rawValue },
            selector: #selector(changePersonality(_:)),
            selected: personality.rawValue
        )

        addSubmenu(
            menu,
            title: "Text Capitalization",
            options: TextStyle.allCases.map { $0.rawValue },
            selector: #selector(changeTextStyle(_:)),
            selected: textStyle.rawValue
        )

        addAction(
            menu,
            voiceEnabled ? "Disable Voice" : "Enable Text to Speech",
            #selector(toggleVoice)
        )

        menu.addItem(NSMenuItem.separator())

        addSubmenu(
            menu,
            title: "Power Settings",
            options: [
                "Speed",
                "Jump",
                "Glow",
                "Shield",
                "Sparkles",
                "Wave"
            ],
            selector: #selector(togglePower(_:)),
            checked: powers
        )

        addAction(
            menu,
            "Change Main RGB Color...",
            #selector(changeMainColor)
        )

        addAction(
            menu,
            "Change Power Color...",
            #selector(changePowerColor)
        )

        addAction(
            menu,
            "Change Outline Color...",
            #selector(changeOutlineColor)
        )

        menu.addItem(NSMenuItem.separator())

        addAction(
            menu,
            "Convert to Symbol",
            #selector(convertToSymbol)
        )

        addAction(
            menu,
            "Open a Mac App You Choose...",
            #selector(openChosenApp)
        )

        addAction(
            menu,
            paused ? "Resume Walking" : "Pause Walking",
            #selector(togglePause)
        )

        addAction(
            menu,
            "Flip Direction",
            #selector(flipDirection)
        )

        addAction(
            menu,
            "Center Character",
            #selector(centerCharacter)
        )

        addAction(
            menu,
            "Quit STICK FRIEND",
            #selector(quitApplication)
        )

        NSMenu.popUpContextMenu(
            menu,
            with: event,
            for: view
        )
    }

    // ====================================
    // RENAME
    // ====================================

    @objc func renameCharacter() {

        let alert = NSAlert()

        alert.messageText = "Rename Character"

        let field = NSTextField(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 250,
                height: 26
            )
        )

        field.stringValue = characterName

        alert.accessoryView = field

        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        if alert.runModal() == .alertFirstButtonReturn {

            let value = field.stringValue.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            if !value.isEmpty {

                characterName = String(value.prefix(30))

                saveSettings()

                setBubble("My name is \(characterName).")
            }
        }
    }

    @objc func inspectCharacter() {

        let alert = NSAlert()

        alert.messageText = "Character Information"

        alert.informativeText = """
        Name: \(characterName)
        Brain: \(brain.rawValue)
        Personality: \(personality.rawValue)
        Main color: \(mainColor.hexValue())
        Powers: \(powers.sorted().joined(separator: ", "))
        Voice: \(voiceEnabled ? "Enabled" : "Disabled")
        """

        alert.runModal()
    }

    // ====================================
    // BRAIN SELECTION
    // ====================================

    @objc func changeBrain(_ item: NSMenuItem) {

        guard let value = item.representedObject as? String,
              let choice = BrainMode(rawValue: value)
        else { return }

        brain = choice

        saveSettings()

        switch choice {

        case .none:
            setBubble("hmmq blorp")

        case .regular:
            setBubble("I'm ready to explore!")

        case .smart:
            setBubble("Smart local behavior enabled.")
        }
    }

    // ====================================
    // PERSONALITY
    // ====================================

    @objc func changePersonality(_ item: NSMenuItem) {

        guard let value = item.representedObject as? String,
              let choice = Personality(rawValue: value)
        else { return }

        personality = choice

        saveSettings()

        if choice == .friendly {
            setBubble("Hello! Let's be friends.")
        } else {
            setBubble("Catch me if you can!")
        }
    }

    // ====================================
    // TEXT STYLE
    // ====================================

    @objc func changeTextStyle(_ item: NSMenuItem) {

        guard let value = item.representedObject as? String,
              let choice = TextStyle(rawValue: value)
        else { return }

        textStyle = choice
        saveSettings()

        setBubble("My text style changed.")
    }

    // ====================================
    // VOICE
    // ====================================

    @objc func toggleVoice() {

        voiceEnabled.toggle()

        saveSettings()

        if voiceEnabled {
            setBubble("Text to speech is enabled.")
        } else {
            synthesizer.stopSpeaking(at: .immediate)
            setBubble("Text only mode enabled.")
        }
    }

    // ====================================
    // POWERS
    // ====================================

    @objc func togglePower(_ item: NSMenuItem) {

        guard let power = item.representedObject as? String
        else { return }

        if powers.contains(power) {
            powers.remove(power)
            setBubble("\(power) disabled.")
        } else {
            powers.insert(power)
            setBubble("\(power) enabled!")
        }

        saveSettings()

        figureView.needsDisplay = true
    }

    // ====================================
    // RGB COLOR PICKERS
    // ====================================

    func chooseColor(
        title: String,
        current: NSColor
    ) -> NSColor? {

        let alert = NSAlert()
        alert.messageText = title

        let well = NSColorWell(
            frame: CGRect(
                x: 0,
                y: 0,
                width: 220,
                height: 40
            )
        )

        well.color = current
        alert.accessoryView = well

        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        return alert.runModal() == .alertFirstButtonReturn
            ? well.color : nil
    }

    @objc func changeMainColor() {

        if let color = chooseColor(
            title: "Main Character Color",
            current: mainColor
        ) {

            mainColor = color
            saveSettings()
            figureView.needsDisplay = true
        }
    }

    @objc func changePowerColor() {

        if let color = chooseColor(
            title: "Power Color",
            current: powerColor
        ) {

            powerColor = color
            saveSettings()
            figureView.needsDisplay = true
        }
    }

    @objc func changeOutlineColor() {

        if let color = chooseColor(
            title: "Power Outline Color",
            current: outlineColor
        ) {

            outlineColor = color
            saveSettings()
            figureView.needsDisplay = true
        }
    }

    // ====================================
    // CONVERT TO SYMBOL
    // ====================================

    @objc func convertToSymbol() {

        let symbol: [String: String] = [
            "name": characterName,
            "color": mainColor.hexValue(),
            "brain": brain.rawValue,
            "personality": personality.rawValue
        ]

        var symbols = UserDefaults.standard.array(
            forKey: "sf.symbols"
        ) as? [[String: String]] ?? []

        symbols.append(symbol)

        UserDefaults.standard.set(
            symbols,
            forKey: "sf.symbols"
        )

        setBubble("I was converted to a symbol!")
    }

    // ====================================
    // OPEN EXPLICITLY CHOSEN MAC APP
    // ====================================

    @objc func openChosenApp() {

        let picker = NSOpenPanel()

        picker.title = "Choose a Mac Application"
        picker.prompt = "Open Selected App"

        picker.canChooseFiles = false
        picker.canChooseDirectories = true

        picker.treatsFilePackagesAsDirectories = false

        NSApp.activate(ignoringOtherApps: true)

        if picker.runModal() == .OK,
           let url = picker.url {

            if url.pathExtension.lowercased() == "app" {

                if NSWorkspace.shared.open(url) {
                    setBubble("Opening your chosen app.")
                } else {
                    setBubble("I couldn't open that app.")
                }

            } else {
                showError("Please choose an application ending in .app.")
            }
        }
    }

    // ====================================
    // WALKING
    // ====================================

    @objc func updateCharacter() {

        let now = Date()

        let delta = CGFloat(
            min(now.timeIntervalSince(previousTime), 0.05)
        )

        previousTime = now

        walkingPhase += delta * 9

        if Date() >= bubbleExpiry {
            bubble = ""
        }

        let mouse = NSEvent.mouseLocation

        let dx = mouse.x - panel.frame.midX
        let dy = mouse.y - panel.frame.midY

        eyeDirection = max(-3, min(3, dx / 35))

        // Brain 1: No Brain

        if brain == .none && now >= nextRandomMove {

            velocity = CGPoint(
                x: CGFloat.random(in: -75...75),
                y: CGFloat.random(in: -30...30)
            )

            nextRandomMove = now.addingTimeInterval(
                Double.random(in: 2...5)
            )
        }

        // Brain 3: Smart local behavior
        // This is a programmed reaction, not a remote AI.

        let distance = hypot(dx, dy)

        if brain == .smart && distance < 170 {

            let directionX: CGFloat = dx >= 0 ? 1 : -1
            let directionY: CGFloat = dy >= 0 ? 1 : -1

            if personality == .friendly {

                velocity.x = -directionX * 80
                velocity.y = -directionY * 30

            } else if distance > 110 {

                velocity.x = directionX * 80
                velocity.y = directionY * 30

            } else {

                velocity.x = -directionX * 80
                velocity.y = -directionY * 30
            }
        }

        if !paused {

            let speed: CGFloat =
                powers.contains("Speed") ? 130 : 65

            if brain != .none && abs(velocity.x) < 5 {
                velocity.x = facingLeft ? -speed : speed
            }

            var newX =
                panel.frame.origin.x + velocity.x * delta

            var newY =
                panel.frame.origin.y + velocity.y * delta

            let activeScreen = panel.screen ?? NSScreen.main

            guard let area = activeScreen?.visibleFrame
            else { return }

            let minimumX = area.minX
            let maximumX = area.maxX - panel.frame.width

            let minimumY = area.minY
            let maximumY = area.maxY - panel.frame.height

            if newX < minimumX {
                newX = minimumX
                velocity.x = abs(velocity.x)
            }

            if newX > maximumX {
                newX = maximumX
                velocity.x = -abs(velocity.x)
            }

            if newY < minimumY {
                newY = minimumY
                velocity.y = abs(velocity.y)
            }

            if newY > maximumY {
                newY = maximumY
                velocity.y = -abs(velocity.y)
            }

            if abs(velocity.x) > 1 {
                facingLeft = velocity.x < 0
            }

            panel.setFrameOrigin(
                CGPoint(x: newX, y: newY)
            )
        }

        figureView.needsDisplay = true
    }

    // ====================================
    // CHARACTER ACTIONS
    // ====================================

    func reactToClick() {
        setBubble("Hi! I'm \(characterName).")
    }

    func flipDirection() {
        facingLeft.toggle()
        velocity.x = -velocity.x
        figureView.needsDisplay = true
    }

    @objc func togglePause() {
        paused.toggle()

        setBubble(
            paused ? "I'm resting." : "Let's walk!"
        )
    }

    @objc func centerCharacter() {

        guard let screen = NSScreen.main
        else { return }

        let area = screen.visibleFrame

        panel.setFrameOrigin(
            CGPoint(
                x: area.midX - panel.frame.width / 2,
                y: area.minY + 60
            )
        )

        panel.orderFrontRegardless()

        setBubble("I'm back!")
    }

    @objc func quitApplication() {
        timer?.invalidate()
        synthesizer.stopSpeaking(at: .immediate)
        NSApp.terminate(nil)
    }
}

// ========================================
// ALAN BECKER STYLE STICK FIGURE
// NO SEPARATE NECK
// ========================================

class StickFigureView: NSView {

    weak var owner: AppDelegate?

    override var isFlipped: Bool {
        return true
    }

    func line(
        _ from: CGPoint,
        _ to: CGPoint,
        color: NSColor,
        width: CGFloat = 6
    ) {

        let path = NSBezierPath()

        path.lineWidth = width
        path.lineCapStyle = .round
        path.lineJoinStyle = .round

        path.move(to: from)
        path.line(to: to)

        color.setStroke()
        path.stroke()
    }

    override func draw(_ dirtyRect: NSRect) {

        super.draw(dirtyRect)

        guard let app = owner else { return }

        let cx = bounds.midX

        let color = app.mainColor

        let phase = app.walkingPhase

        let swing = sin(phase) * 9
        let oppositeSwing = sin(phase + .pi) * 9

        let jump: CGFloat =
            app.powers.contains("Jump")
                ? sin(phase * 1.8) * 5
                : 0

        let direction: CGFloat =
            app.facingLeft ? -1 : 1

        // --------------------------------
        // 1. POWER EFFECTS BEHIND FIGURE
        // --------------------------------

        if app.powers.contains("Glow") {

            let glow = NSBezierPath(
                ovalIn: CGRect(
                    x: cx - 55,
                    y: 55,
                    width: 110,
                    height: 115
                )
            )

            app.powerColor
                .withAlphaComponent(0.25)
                .setFill()

            glow.fill()
        }

        if app.powers.contains("Shield") {

            let shield = NSBezierPath(
                ovalIn: CGRect(
                    x: cx - 65,
                    y: 38,
                    width: 130,
                    height: 176
                )
            )

            shield.lineWidth = 3
            app.outlineColor.setStroke()
            shield.stroke()
        }

        // --------------------------------
        // 2. STICK FIGURE BODY
        // --------------------------------

        // The torso begins directly at the
        // bottom edge of the hollow head.
        // There is NO separate neck segment.

        let headCenterY: CGFloat = 63
        let headRadius: CGFloat = 19

        let headBottom = headCenterY + headRadius

        let torsoStart = headBottom - 1
        let torsoEnd: CGFloat = 155

        // BODY

        line(
            CGPoint(x: cx, y: torsoStart - jump),
            CGPoint(x: cx, y: torsoEnd - jump),
            color: color,
            width: 7
        )

        // ARMS: joined directly to upper body

        let shoulderY: CGFloat = 105

        line(
            CGPoint(x: cx, y: shoulderY - jump),
            CGPoint(
                x: cx - direction * 30,
                y: shoulderY + 24 + swing - jump
            ),
            color: color,
            width: 6
        )

        line(
            CGPoint(x: cx, y: shoulderY - jump),
            CGPoint(
                x: cx + direction * 30,
                y: shoulderY + 24 + oppositeSwing - jump
            ),
            color: color,
            width: 6
        )

        // LEGS: joined directly to lower body

        line(
            CGPoint(x: cx, y: torsoEnd - jump),
            CGPoint(
                x: cx - direction * 27 + swing,
                y: 210 - jump
            ),
            color: color,
            width: 6
        )

        line(
            CGPoint(x: cx, y: torsoEnd - jump),
            CGPoint(
                x: cx + direction * 27 + oppositeSwing,
                y: 210 - jump
            ),
            color: color,
            width: 6
        )

        // --------------------------------
        // 3. HOLLOW HEAD DRAWN LAST
        // --------------------------------

        // Drawing the head last covers the
        // torso's connection point so it
        // looks like a continuous stick figure.

        let head = NSBezierPath(
            ovalIn: CGRect(
                x: cx - headRadius,
                y: headCenterY - headRadius - jump,
                width: headRadius * 2,
                height: headRadius * 2
            )
        )

        head.lineWidth = 6
        color.setStroke()
        head.stroke()

        // --------------------------------
        // 4. EYES
        // --------------------------------

        for eye in [-7.0, 7.0] {

            let eyePath = NSBezierPath(
                ovalIn: CGRect(
                    x: cx + eye + app.eyeDirection - 2,
                    y: headCenterY - 2 - jump,
                    width: 4,
                    height: 4
                )
            )

            color.setFill()
            eyePath.fill()
        }

        // --------------------------------
        // 5. POWER DECORATIONS
        // --------------------------------

        if app.powers.contains("Sparkles") {

            let text = NSAttributedString(
                string: "✦",
                attributes: [
                    .font: NSFont.systemFont(ofSize: 22),
                    .foregroundColor: app.powerColor
                ]
            )

            text.draw(
                at: CGPoint(x: cx + 37, y: 43)
            )
        }

        if app.powers.contains("Wave") {

            let wave = NSAttributedString(
                string: "👋",
                attributes: [
                    .font: NSFont.systemFont(ofSize: 15)
                ]
            )

            wave.draw(
                at: CGPoint(x: cx + 30, y: 58)
            )
        }

        // --------------------------------
        // 6. CHARACTER NAME
        // --------------------------------

        let name = app.characterName as NSString

        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: 13),
            .foregroundColor: color
        ]

        let nameSize = name.size(
            withAttributes: attributes
        )

        name.draw(
            at: CGPoint(
                x: cx - nameSize.width / 2,
                y: 225
            ),
            withAttributes: attributes
        )

        // --------------------------------
        // 7. SPEECH BUBBLE
        // --------------------------------

        if Date() < app.bubbleExpiry &&
           !app.bubble.isEmpty {

            let text = app.bubble as NSString

            let textAttributes: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 11),
                .foregroundColor: color
            ]

            let textSize = text.size(
                withAttributes: textAttributes
            )

            let width = min(
                max(textSize.width + 18, 65),
                bounds.width - 8
            )

            let bubble = NSBezierPath(
                roundedRect: CGRect(
                    x: cx - width / 2,
                    y: 5,
                    width: width,
                    height: 28
                ),
                xRadius: 8,
                yRadius: 8
            )

            NSColor.white.setFill()
            bubble.fill()

            NSColor.gray
                .withAlphaComponent(0.4)
                .setStroke()

            bubble.stroke()

            text.draw(
                at: CGPoint(
                    x: cx - textSize.width / 2,
                    y: 13
                ),
                withAttributes: textAttributes
            )
        }
    }

    // --------------------------------
    // MOUSE CONTROLS
    // --------------------------------

    override func mouseDown(with event: NSEvent) {

        if event.clickCount > 1 {
            owner?.flipDirection()
        } else {
            owner?.reactToClick()
        }
    }

    override func mouseDragged(with event: NSEvent) {

        guard let owner = owner else { return }

        let origin = owner.panel.frame.origin

        owner.panel.setFrameOrigin(
            CGPoint(
                x: origin.x + event.deltaX,
                y: origin.y - event.deltaY
            )
        )
    }

    override func rightMouseDown(with event: NSEvent) {

        owner?.showMenu(
            event,
            view: self
        )
    }
}
