import ServiceManagement
import Carbon
import Foundation

struct Node {
  let label: String
  let children: [Node]

  init(_ label: String, _ children: [Node] = []) {
    self.label = label
    self.children = children
  }
}

func matches(_ node: Node, title: String? = "ShowNotes", minimized: Bool = false) -> Bool {
  isPresentationWindow(
    node, title: title, minimized: minimized,
    description: { $0.label }, children: { $0.children })
}

let card = Node("Card 3 title")
assert(matches(card))
assert(matches(Node("window", [Node("Card 1 notes")])))
assert(!matches(card, title: nil))
assert(!matches(card, title: "Settings"))
assert(!matches(card, minimized: true))
assert(!matches(Node("Deck title")))
assert(!matches(Node("Card 3 notes editor")))
let nested = (0..<4).reduce(card) { child, _ in Node("", [child]) }
assert(matches(nested))
assert(!matches(Node("", [nested])))
assert(matches(Node("", Array(repeating: Node(""), count: 19) + [card])))
assert(!matches(Node("", Array(repeating: Node(""), count: 20) + [card])))
print("Card detection tests passed")

let defaults = Shortcut.defaults
let a = Shortcut(code: 0, modifiers: controlKey | cmdKey)
let b = Shortcut(code: 1, modifiers: controlKey | cmdKey)
let keys = HotKeys()
var held: [Shortcut: UInt32] = [:]
func acquire(_ key: Shortcut, _ id: UInt32) -> (() -> Void)? {
  guard key != b else { return nil }
  precondition(held[key] == nil)
  held[key] = id
  return { held.removeValue(forKey: key) }
}
assert(defaults.map { $0.label } == ["⌃⌥⌘→", "⌃⌥⌘←"])
assert(keys.apply(defaults, system: nil, register: acquire) != nil)
assert(keys.apply(defaults, system: [defaults[0]], register: acquire) != nil)
assert(keys.apply([a, a], system: [], register: acquire) != nil)
assert(!Shortcut(code: 0, modifiers: 0).valid)
assert(!Shortcut(code: 0, modifiers: shiftKey).valid)
assert(held.isEmpty)
assert(keys.apply(defaults, system: [], register: acquire) == nil)
let original = held
assert(keys.apply([a, b], system: [], register: acquire) != nil)
assert(held == original && keys.active == defaults)
assert(keys.apply(defaults.reversed(), system: [], register: acquire) == nil)
assert(held == original && keys.action(for: held[defaults[0]]!) == 1)
assert(keys.apply([a, defaults[0]], system: [], register: acquire) == nil)
assert(held.count == 2 && held[defaults[1]] == nil)
assert(keys.action(for: original[defaults[1]]!) == nil)
let encoded = try JSONEncoder().encode(keys.active)
let decoded = try JSONDecoder().decode([Shortcut].self, from: encoded)
assert(decoded == keys.active)
print("Shortcut tests passed")

if #available(macOS 13.0, *) {
  var status = SMAppService.Status.notRegistered
  var settingsOpened = 0
  var approvalNeeded = false
  let login = LoginItem(
    status: { status },
    register: { status = approvalNeeded ? .requiresApproval : .enabled },
    unregister: { status = .notRegistered },
    openSettings: { settingsOpened += 1 })
  try login.toggle()
  assert(status == .enabled)
  try login.toggle()
  assert(status == .notRegistered && settingsOpened == 0)
  approvalNeeded = true
  try login.toggle()
  assert(status == .requiresApproval && settingsOpened == 1)
  try login.toggle()
  assert(settingsOpened == 2)
  print("Login item tests passed")
}

for version in ["2.0", "2.0.0", "2.0.12"] {
  assert(supportsShowNotes(version))
}
for version in [nil, "1.9", "2", "2.0.", "2.0.beta", "2.0.1.2", "2.1", "3.0"] {
  assert(!supportsShowNotes(version))
}
print("ShowNotes version tests passed")
