import AppKit

let arguments = CommandLine.arguments
guard arguments.count == 3,
      let icon = NSImage(contentsOfFile: arguments[1]),
      NSWorkspace.shared.setIcon(icon, forFile: URL(fileURLWithPath: arguments[2]).path, options: [])
else {
    fputs("Could not set the disk image’s Finder icon.\n", stderr)
    exit(1)
}
