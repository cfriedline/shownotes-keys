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
