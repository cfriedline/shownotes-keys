// Bound the search because every Accessibility query crosses a process boundary.
func isPresentationWindow<Node>(
  _ window: Node, title: String?, minimized: Bool,
  description: (Node) -> String?, children: (Node) -> [Node]
) -> Bool {
  guard title == "ShowNotes", !minimized else { return false }

  func containsCard(_ node: Node, depth: Int) -> Bool {
    if let label = description(node), label.hasPrefix("Card "),
      label.hasSuffix(" title") || label.hasSuffix(" notes")
    {
      return true
    }
    guard depth < 4 else { return false }
    return children(node).prefix(20).contains { containsCard($0, depth: depth + 1) }
  }

  return containsCard(window, depth: 0)
}
