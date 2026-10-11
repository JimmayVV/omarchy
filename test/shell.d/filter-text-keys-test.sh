#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

run_node_test <<'JS'
const fs = require('fs')
const utilQml = fs.readFileSync(path.join(root, 'shell/Commons/Util.qml'), 'utf8')
const menuQml = fs.readFileSync(path.join(root, 'shell/plugins/menu/Menu.qml'), 'utf8')
const imagePickerQml = fs.readFileSync(path.join(root, 'shell/plugins/image-picker/ImagePicker.qml'), 'utf8')

const match = utilQml.match(/function typesFilterText\((\w+)\) \{([\s\S]*?)\n  \}\n/)
assert(match, 'Util defines typesFilterText')

// Qt::KeyboardModifier values, as QML sees them.
const Qt = {
  NoModifier: 0x00000000,
  ShiftModifier: 0x02000000,
  ControlModifier: 0x04000000,
  AltModifier: 0x08000000,
  MetaModifier: 0x10000000,
  KeypadModifier: 0x20000000
}
const typesFilterText = new Function('Qt', match[1], match[2])
const types = (text, modifiers) => typesFilterText(Qt, { text, modifiers })

assert(types('a', Qt.NoModifier), 'a plain key types into the filter')
assert(types('A', Qt.ShiftModifier), 'a shifted key types into the filter')
assert(types('7', Qt.KeypadModifier), 'a keypad digit types into the filter')
assert(types('+', Qt.KeypadModifier), 'a keypad operator types into the filter')
assert(types('7', Qt.ShiftModifier | Qt.KeypadModifier), 'a shifted keypad key types into the filter')
assert(!types('a', Qt.ControlModifier), 'a Ctrl chord does not type')
assert(!types('a', Qt.AltModifier), 'an Alt chord does not type')
assert(!types('a', Qt.MetaModifier), 'a Super chord does not type')
assert(!types('7', Qt.ControlModifier | Qt.KeypadModifier), 'a Ctrl chord on the keypad does not type')
assert(!types('', Qt.KeypadModifier), 'a keypad key without text (NumLock off) does not type')
assert(!types('\r', Qt.KeypadModifier), 'keypad Enter does not type')
assert(!types('\x7f', Qt.NoModifier), 'Delete does not type')
assert(!types('ab', Qt.NoModifier), 'multi-character input does not type')

assert(/\} else if \(Util\.typesFilterText\(event\)\) \{\s*root\.setFilter\(root\.filterText \+ event\.text\)/.test(menuQml), 'menu types filter text through Util.typesFilterText')
assert(/\} else if \(root\.filterable && Util\.typesFilterText\(event\)\) \{\s*root\.updateFilter\(root\.filterText \+ event\.text\)/.test(imagePickerQml), 'image picker types filter text through Util.typesFilterText')
JS
