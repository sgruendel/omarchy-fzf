import QtQuick

// Same contract as Omarchy's gate: after a reset the first sample only records
// where the pointer is, and later samples count once they move past threshold.
// The test runner replaces this file with Omarchy's own when it is installed.
QtObject {
  property Item referenceItem: null
  property real threshold: 1
  property var last: null

  function reset() { last = null }

  function moved(item, mouse) {
    var point = item.mapToItem(referenceItem || item, mouse.x, mouse.y)
    var didMove = last !== null
      && (Math.abs(point.x - last.x) > threshold || Math.abs(point.y - last.y) > threshold)
    if (last === null || didMove) last = point
    return didMove
  }
}
