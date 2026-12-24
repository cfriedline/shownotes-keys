func supportsShowNotes(_ version: String?) -> Bool {
  guard let version else { return false }
  let parts = version.split(separator: ".", omittingEmptySubsequences: false)
  guard parts.count == 2 || parts.count == 3, parts[0] == "2", parts[1] == "0" else {
    return false
  }
  return parts.count == 2 || (!parts[2].isEmpty && parts[2].allSatisfy { $0.isASCII && $0.isNumber })
}
