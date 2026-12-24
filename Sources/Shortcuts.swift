import Carbon
import Foundation

struct Shortcut: Hashable, Codable {
  let code: Int
  let modifiers: Int

  static let defaults = [kVK_RightArrow, kVK_LeftArrow].map {
    Shortcut(code: $0, modifiers: controlKey | optionKey | cmdKey)
  }
  static let flags = [(controlKey, "⌃"), (optionKey, "⌥"), (shiftKey, "⇧"), (cmdKey, "⌘")]
  static let mask = flags.reduce(0) { $0 | $1.0 }
  static let choices: [(Int, String)] =
    [
      (kVK_LeftArrow, "←"), (kVK_RightArrow, "→"), (kVK_UpArrow, "↑"), (kVK_DownArrow, "↓"),
      (kVK_PageUp, "Page Up"), (kVK_PageDown, "Page Down"), (kVK_Home, "Home"), (kVK_End, "End"),
      (kVK_Space, "Space"),
    ]
    + Array(
      zip(
        [
          kVK_ANSI_A, kVK_ANSI_B, kVK_ANSI_C, kVK_ANSI_D, kVK_ANSI_E, kVK_ANSI_F,
          kVK_ANSI_G, kVK_ANSI_H, kVK_ANSI_I, kVK_ANSI_J, kVK_ANSI_K, kVK_ANSI_L, kVK_ANSI_M,
          kVK_ANSI_N, kVK_ANSI_O, kVK_ANSI_P, kVK_ANSI_Q, kVK_ANSI_R, kVK_ANSI_S, kVK_ANSI_T,
          kVK_ANSI_U, kVK_ANSI_V, kVK_ANSI_W, kVK_ANSI_X, kVK_ANSI_Y, kVK_ANSI_Z,
          kVK_ANSI_0, kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5, kVK_ANSI_6,
          kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9,
        ], "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789".map(String.init)))

  var label: String {
    let prefix = Self.flags.filter { modifiers & $0.0 != 0 }.map { $0.1 }.joined()
    return prefix + (Self.choices.first { $0.0 == code }?.1 ?? "?")
  }

  var valid: Bool {
    modifiers & Self.mask == modifiers && modifiers & (cmdKey | controlKey | optionKey) != 0
      && Self.choices.contains { $0.0 == code }
  }

  static func systemKeys() -> Set<Shortcut>? {
    var raw: Unmanaged<CFArray>?
    guard CopySymbolicHotKeys(&raw) == noErr,
      let entries = raw?.takeRetainedValue() as? [[String: Any]]
    else { return nil }
    return Set(
      entries.compactMap { entry in
        guard entry[kHISymbolicHotKeyEnabled as String] as? Bool == true,
          let code = entry[kHISymbolicHotKeyCode as String] as? Int,
          let mods = entry[kHISymbolicHotKeyModifiers as String] as? Int
        else { return nil }
        return Shortcut(code: code, modifiers: mods & mask)
      })
  }
}

let signature: OSType = 0x534E_4B59  // SNKY

final class HotKeys {
  private(set) var active: [Shortcut] = []
  private var ids: [Shortcut: UInt32] = [:]
  private var nextID: UInt32 = 1
  private var release: [Shortcut: () -> Void] = [:]

  func action(for id: UInt32) -> Int? {
    active.firstIndex { ids[$0] == id }
  }

  static func register(_ shortcut: Shortcut, id: UInt32) -> (() -> Void)? {
    var ref: EventHotKeyRef?
    let status = RegisterEventHotKey(
      UInt32(shortcut.code), UInt32(shortcut.modifiers),
      EventHotKeyID(signature: signature, id: id), GetApplicationEventTarget(),
      UInt32(kEventHotKeyExclusive), &ref)
    guard status == noErr, let key = ref else { return nil }
    return { UnregisterEventHotKey(key) }
  }

  // Acquire both keys before retiring old registrations. Swapping actions needs no re-registration.
  func apply(
    _ pair: [Shortcut], system: Set<Shortcut>? = Shortcut.systemKeys(),
    register: (Shortcut, UInt32) -> (() -> Void)? = HotKeys.register
  ) -> String? {
    guard pair.count == 2, pair.allSatisfy({ $0.valid }) else {
      return "Include Control, Option, or Command in each shortcut."
    }
    guard pair[0] != pair[1] else { return "Choose different shortcuts for next and previous." }
    guard let system else { return "Couldn’t check macOS shortcuts. Try again before saving." }
    if let conflict = pair.first(where: system.contains) {
      return "\(conflict.label) is enabled in macOS Keyboard Shortcuts. Choose another combination."
    }
    var pending: [Shortcut: () -> Void] = [:]
    var newIDs: [Shortcut: UInt32] = [:]
    for key in pair where release[key] == nil {
      let id = nextID
      nextID += 1
      guard let undo = register(key, id) else {
        for cancel in pending.values { cancel() }
        return "\(key.label) is already in use or unavailable. Choose another combination."
      }
      pending[key] = undo
      newIDs[key] = id
    }
    for old in active where !pair.contains(old) {
      release.removeValue(forKey: old)?()
      ids.removeValue(forKey: old)
    }
    release.merge(pending) { _, new in new }
    ids.merge(newIDs) { _, new in new }
    active = pair
    return nil
  }

  deinit { for cancel in release.values { cancel() } }
}
