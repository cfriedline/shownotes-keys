import AppKit
import Carbon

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

func sendArrow(_ code: Int) {
  guard
    let target = NSRunningApplication.runningApplications(
      withBundleIdentifier: "com.shownotes.app"
    ).first, !target.isHidden
  else { return }

  let pid = target.processIdentifier
  let element = AXUIElementCreateApplication(pid)
  AXUIElementSetMessagingTimeout(element, 0.25)
  guard let windows = attribute(element, kAXWindowsAttribute) as? [AXUIElement],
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
  let alert = NSAlert()
  alert.messageText = "ShowNotes Keys couldn’t start"
  alert.informativeText = message
  alert.runModal()
  exit(1)
}

let signature: OSType = 0x534E_4B59  // SNKY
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
      arrows.indices.contains(Int(hotKey.id))
    else { return OSStatus(eventNotHandledErr) }
    sendArrow(arrows[Int(hotKey.id)])
    return noErr
  }, 1, &hotKeyEvent, nil, nil)
guard result == noErr else { fail("Couldn’t install the keyboard handler (\(result)).") }

var keys = [EventHotKeyRef]()
for (index, code) in arrows.enumerated() {
  var ref: EventHotKeyRef?
  let status = RegisterEventHotKey(
    UInt32(code), UInt32(controlKey | optionKey | cmdKey),
    EventHotKeyID(signature: signature, id: UInt32(index)), GetApplicationEventTarget(), 0, &ref)
  guard status == noErr, let key = ref else {
    fail(
      "Couldn’t register ⌃⌥⌘\(index == 0 ? "→" : "←") (\(status)). Quit any other copy or free the shortcut and try again."
    )
  }
  keys.append(key)
}

let bar = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
bar.button?.title = "⇆"
bar.button?.toolTip = "ShowNotes Keys"
let menu = NSMenu()
for title in ["ShowNotes Keys", "Next card    ⌃⌥⌘→", "Previous card    ⌃⌥⌘←"] {
  menu.addItem(withTitle: title, action: nil, keyEquivalent: "")
}
menu.addItem(.separator())
menu.addItem(
  withTitle: "Quit ShowNotes Keys", action: #selector(NSApplication.terminate(_:)),
  keyEquivalent: "")
bar.menu = menu
app.run()
