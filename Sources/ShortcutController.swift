import AppKit

private final class ShortcutRow {
  let view = NSStackView()
  let buttons = ["Control", "Option", "Shift", "Command"].map {
    NSButton(checkboxWithTitle: $0, target: nil, action: nil)
  }
  let popup = NSPopUpButton()

  init(_ title: String, shortcut: Shortcut) {
    let label = NSTextField(labelWithString: title)
    label.widthAnchor.constraint(equalToConstant: 100).isActive = true
    view.addArrangedSubview(label)
    for (button, flag) in zip(buttons, Shortcut.flags) {
      button.state = shortcut.modifiers & flag.0 == 0 ? .off : .on
      button.setAccessibilityLabel(title + " " + button.title)
      view.addArrangedSubview(button)
    }
    popup.setAccessibilityLabel(title + " key")
    for (code, name) in Shortcut.choices {
      popup.addItem(withTitle: name)
      popup.lastItem?.tag = code
    }
    popup.selectItem(withTag: shortcut.code)
    popup.widthAnchor.constraint(equalToConstant: 105).isActive = true
    view.addArrangedSubview(popup)
  }

  var shortcut: Shortcut {
    let modifiers = zip(buttons, Shortcut.flags).reduce(0) {
      $0 | ($1.0.state == .on ? $1.1.0 : 0)
    }
    return Shortcut(code: popup.selectedTag(), modifiers: modifiers)
  }
}

final class ShortcutController: NSObject, NSMenuDelegate {
  private let bar = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  private let accessNotice = NSMenuItem(
    title: "Allow Access to ShowNotes…", action: #selector(requestAccess), keyEquivalent: "")
  private let versionNotice = NSMenuItem(
    title: "Requires ShowNotes 2.0.x", action: nil, keyEquivalent: "")
  private let names = ["Next card", "Previous card"]
  private let preference = "cardShortcuts"
  private var selected = Shortcut.defaults

  func start() {
    if let data = UserDefaults.standard.data(forKey: preference),
      let saved = try? JSONDecoder().decode([Shortcut].self, from: data),
      saved.count == 2, saved.allSatisfy({ $0.valid })
    {
      selected = saved
    }
    let error = hotKeys.apply(selected)
    updateMenu()
    if let error {
      DispatchQueue.main.async { self.edit(message: error) }
    }
  }

  private func updateMenu() {
    refreshAccess()
    let menu = NSMenu()
    menu.delegate = self
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    let title = version.map { "ShowNotes Keys \($0)" } ?? "ShowNotes Keys"
    menu.addItem(withTitle: title, action: nil, keyEquivalent: "")
    accessNotice.menu?.removeItem(accessNotice)
    accessNotice.target = self
    menu.addItem(accessNotice)
    versionNotice.menu?.removeItem(versionNotice)
    menu.addItem(versionNotice)
    if hotKeys.active.isEmpty {
      menu.addItem(withTitle: "Shortcuts inactive", action: nil, keyEquivalent: "")
    }
    for (name, key) in zip(names, hotKeys.active) {
      menu.addItem(withTitle: name + "    " + key.label, action: nil, keyEquivalent: "")
    }
    menu.addItem(.separator())
    menu.addItem(withTitle: "Keyboard Shortcuts…", action: #selector(configure), keyEquivalent: "")
      .target = self
    if #available(macOS 13.0, *) {
      menu.addItem(withTitle: "Launch at Login", action: #selector(toggleLogin), keyEquivalent: "")
        .target = self
    }
    menu.addItem(.separator())
    menu.addItem(
      withTitle: "Quit ShowNotes Keys", action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "")
    bar.menu = menu
  }

  func showAccessWarning() {
    accessNotice.isHidden = false
    bar.button?.title = "⇆ ⚠"
    bar.button?.toolTip = "ShowNotes Keys needs permission to control ShowNotes"
  }

  private func refreshAccess() {
    if !smokeTest && !hasShowNotesAccess() {
      showAccessWarning()
      return
    }
    accessNotice.isHidden = true
    bar.button?.title = hotKeys.active.isEmpty ? "⇆ ⚠" : "⇆"
    bar.button?.toolTip = "ShowNotes Keys"
  }

  @objc private func requestAccess() {
    _ = hasShowNotesAccess(prompt: true)
    refreshAccess()
  }

  func menuNeedsUpdate(_ menu: NSMenu) {
    refreshAccess()
    versionNotice.isHidden = runningShowNotes.map(isSupported) ?? true
    guard #available(macOS 13.0, *),
      let item = menu.items.first(where: { $0.action == #selector(toggleLogin) })
    else { return }
    let status = LoginItem().status()
    item.state = status == .enabled ? .on : .off
    item.title = status == .requiresApproval ? "Launch at Login (Approval Required)…" : "Launch at Login"
  }

  @available(macOS 13.0, *)
  @objc private func toggleLogin() {
    do {
      try LoginItem().toggle()
    } catch {
      let alert = NSAlert()
      alert.messageText = "Couldn’t change Launch at Login"
      alert.informativeText = error.localizedDescription
        + "\n\nOpen the installed copy of ShowNotes Keys and check Login Items in System Settings."
      alert.addButton(withTitle: "OK")
      alert.addButton(withTitle: "Open Login Items")
      NSApp.activate(ignoringOtherApps: true)
      if alert.runModal() == .alertSecondButtonReturn { LoginItem().openSettings() }
    }
  }

  @objc private func configure() { edit(message: nil) }

  private func edit(message: String?) {
    NSApp.activate(ignoringOtherApps: true)
    var pair = selected
    var warning = message
    while true {
      let alert = NSAlert()
      alert.messageText = "ShowNotes Keys shortcuts"
      alert.informativeText =
        "Choose a key and at least one of Control, Option, or Command for each action. Save checks macOS and registered global shortcuts. Individual apps may use other shortcuts."
      let rows = zip(names, pair).map { ShortcutRow($0, shortcut: $1) }
      let stack = NSStackView(views: rows.map { $0.view })
      stack.orientation = .vertical
      stack.spacing = 14
      if let warning {
        let error = NSTextField(wrappingLabelWithString: warning)
        error.textColor = .systemRed
        error.preferredMaxLayoutWidth = 490
        stack.addArrangedSubview(error)
      }
      stack.frame.size = stack.fittingSize
      alert.accessoryView = stack
      alert.addButton(withTitle: "Save")
      alert.addButton(withTitle: "Cancel")
      alert.addButton(withTitle: "Restore Defaults")
      switch alert.runModal() {
      case .alertFirstButtonReturn:
        pair = rows.map { $0.shortcut }
        warning = hotKeys.apply(pair)
        if warning != nil { continue }
        selected = pair
        UserDefaults.standard.set(try? JSONEncoder().encode(pair), forKey: preference)
        updateMenu()
        return
      case .alertThirdButtonReturn:
        pair = Shortcut.defaults
        warning = nil
      default: return
      }
    }
  }
}
