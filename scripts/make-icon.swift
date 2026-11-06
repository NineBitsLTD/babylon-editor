// Builds the extension icon (resources/icon.png, the "icon" of package.json) from the app icon of
// claude-ai (resources/icon-atom.png: the atom, black with a thin white outline on a transparent
// background) with the label BABYLON in the bottom right corner, in the same black with a white
// outline, so it reads on light and dark backgrounds.
//
//   swift scripts/make-icon.swift
//
// Run from the project root.

import AppKit
import Foundation

let source = "resources/icon-atom.png"
let output = "resources/icon.png"
let N = 1024              // drawing size; the atom icon is 1024 px
let size = 256            // the size written (the Marketplace shows 128 px, 256 px on Retina screens)
let label = "BABYLON"
let margin: CGFloat = 24  // free space to the right and below the label, at the drawing size
let labelWidth: CGFloat = 560
let outline: CGFloat = 26 // width of the white outline of the label (stroke, half of it outside)
let atomScale: CGFloat = 0.9 // the atom is made smaller towards the top left, so the label does not cover it

guard let atom = NSImage(contentsOfFile: source) else { fatalError("cannot read \(source)") }

let space = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: nil, width: N, height: N, bitsPerComponent: 8, bytesPerRow: N * 4, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

let atomSide = CGFloat(N) * atomScale
atom.draw(in: NSRect(x: 0, y: CGFloat(N) - atomSide, width: atomSide, height: atomSide))

// The label: a condensed black face sized to labelWidth, its baseline above the bottom margin
let font = NSFont(name: "HelveticaNeue-CondensedBlack", size: 100) ?? NSFont.systemFont(ofSize: 100, weight: .black)
let probe = NSAttributedString(string: label, attributes: [.font: font]).size()
let fitted = font.withSize(100 * labelWidth / probe.width)
let text = NSAttributedString(string: label, attributes: [.font: fitted])
let box = text.size()
let origin = NSPoint(x: CGFloat(N) - margin - outline / 2 - box.width, y: margin + outline / 2 - fitted.descender)
// White outline first, then the black letters over it
NSAttributedString(string: label, attributes: [
  .font: fitted, .strokeColor: NSColor.white, .strokeWidth: 100 * outline / fitted.pointSize,
]).draw(at: origin)
NSAttributedString(string: label, attributes: [.font: fitted, .foregroundColor: NSColor.black]).draw(at: origin)

// Scaled down to the icon size
let big = ctx.makeImage()!
let small = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4, space: space,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
small.interpolationQuality = .high
small.draw(big, in: CGRect(x: 0, y: 0, width: size, height: size))
let rep = NSBitmapImageRep(cgImage: small.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: output))
print("wrote \(output) (\(size) px)")
