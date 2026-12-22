#!/bin/sh
# Builds PCQZ Viewer.app for Apple silicon and Intel, with an ad hoc signature.
set -e
B="PCQZ Viewer.app/Contents/MacOS/PCQZViewer"
swiftc -O -target arm64-apple-macos13 main.swift -o a.arm64 & swiftc -O -target x86_64-apple-macos13 main.swift -o a.x86_64 & wait
lipo -create a.arm64 a.x86_64 -output "$B"; rm a.arm64 a.x86_64; strip -x "$B"
codesign --force -s - "PCQZ Viewer.app"
