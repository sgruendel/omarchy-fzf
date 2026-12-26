import QtQuick

// A plain item in the test window instead of a layer-shell surface.
Item {
  property bool shown: false

  visible: shown
  width: 1000
  height: 700
}
