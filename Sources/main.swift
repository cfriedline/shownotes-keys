import AppKit
import Carbon

let smokeTest = CommandLine.arguments.contains("--smoke-test")
let app = NSApplication.shared
app.setActivationPolicy(.accessory)

func attribute(_ node: AXUIElement, _ key: String) -> AnyObject? {
  var value: CFTypeRef?
  guard AXUIElementCopyAttributeValue(node, key as CFString, &value) == .success else {
    return nil
  }
  return value
}

func hasCard(_ window: AXUIElement) -> Bool {
  isPresentationWindow(
    window, title: attribute(window, kAXTitleAttribute) as? String,
    minimized: attribute(window, kAXMinimizedAttribute) as? Bool ?? false,
    description: { attribute($0, kAXDescriptionAttribute) as? String },
    children: { attribute($0, kAXChildrenAttribute) as? [AXUIElement] ?? [] }
  )
}

let showNotesID = "com.shownotes.app"

func hasShowNotesAccess(prompt: Bool = false) -> Bool {
  var options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt]
  if #available(macOS 27.3, *) {
    // The string value of kAXTrustedCheckOptionTargetBundleIdentifier lets older SDKs build this.
    options["AXTrustedCheckOptionTargetBundleIdentifier"] = showNotesID
  }
  return AXIsProcessTrustedWithOptions(options as CFDictionary)
}

var runningShowNotes: NSRunningApplication? {
  NSRunningApplication.runningApplications(withBundleIdentifier: showNotesID).first
}

func isSupported(_ target: NSRunningApplication) -> Bool {
  guard let url = target.bundleURL, let bundle = Bundle(url: url) else { return false }
  return supportsShowNotes(bundle.infoDictionary?["CFBundleShortVersionString"] as? String)
}

func sendArrow(_ code: Int) {
  guard let target = runningShowNotes, !target.isHidden, isSupported(target) else { return }

  let pid = target.processIdentifier
  let element = AXUIElementCreateApplication(pid)
  AXUIElementSetMessagingTimeout(element, 0.25)
  var value: CFTypeRef?
  let result = AXUIElementCopyAttributeValue(element, kAXWindowsAttribute as CFString, &value)
  if result == .apiDisabled {
    controller.showAccessWarning()
    // Ask First grants can require a fresh request when the user presses a shortcut.
    if #available(macOS 27.3, *) { _ = hasShowNotesAccess(prompt: true) }
    return
  }
  guard let windows = value as? [AXUIElement],
    windows.contains(where: hasCard)
  else { return }

  // Keep focus in the foreground app and strip the shortcut modifiers.
  for down in [true, false] {
    let event = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(code), keyDown: down)
    event?.flags = [.maskNumericPad, .maskSecondaryFn]
    event?.postToPid(pid)
  }
}

func fail(_ message: String) -> Never {
  if smokeTest {
    fputs(message + "\n", stderr)
    exit(1)
  }
  let alert = NSAlert()
  alert.messageText = "ShowNotes Keys couldn’t start"
  alert.informativeText = message
  alert.runModal()
  exit(1)
}

let hotKeys = HotKeys()
let arrows = [kVK_RightArrow, kVK_LeftArrow]
var hotKeyEvent = EventTypeSpec(
  eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
let result = InstallEventHandler(
  GetApplicationEventTarget(),
  { _, event, _ in
    var hotKey = EventHotKeyID()
    let status = GetEventParameter(
      event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
      nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKey)
    guard status == noErr, hotKey.signature == signature,
      let action = hotKeys.action(for: hotKey.id)
    else { return OSStatus(eventNotHandledErr) }
    if app.modalWindow == nil { sendArrow(arrows[action]) }
    return noErr
  }, 1, &hotKeyEvent, nil, nil)
guard result == noErr else { fail("Couldn’t install the keyboard handler (\(result)).") }

let controller = ShortcutController()
controller.start()
if smokeTest {
  guard hotKeys.active.count == 2 else { fail("Could not register both shortcuts.") }
  DispatchQueue.main.async {
    print("Menu bar app started with both shortcuts registered.")
    app.terminate(nil)
  }
}
app.run()
