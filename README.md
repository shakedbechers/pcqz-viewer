# PCQZ Viewer for Mac

A small free Mac app that opens `.pcqz` label files, shows the label with its barcode, and prints it.

PCQZ is a simple text format defined in this repo. It is new and not an industry standard. If somebody sent you a `.pcqz` file from another program, this app may not read it.

## Download

[PCQZ Viewer 1.1 for Mac (zip)](https://github.com/shakedbechers/pcqz-viewer/releases/download/v1.1/PCQZ-Viewer-1.1-mac.zip), for Apple silicon and Intel, macOS 13 or later.

The app is new, made by one person, and not notarized by Apple. macOS may block it when you first open it.

## The format

Plain text, one `key: value` per line. `title` is shown large and `barcode` is drawn as Code 128. Lines that start with `#` are skipped. See [`sample.pcqz`](sample.pcqz).

## What it does not do

No network access, no accounts, and it does not write files. The whole program is in [`main.swift`](main.swift). Build it with `sh build.sh`.
