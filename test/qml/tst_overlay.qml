import QtQuick
import QtTest
import Quickshell

Item {
  id: host
  width: 1000
  height: 700

  property var overlay: null

  Component {
    id: shellComponent
    QtObject { function hide(id) { host.overlay.close() } }
  }

  TestCase {
    name: "Overlay"
    when: windowShown

    function find(item, matches) {
      if (matches(item)) return item
      for (var i = 0; i < item.children.length; i++) {
        var found = find(item.children[i], matches)
        if (found) return found
      }
      return null
    }

    function resultList() {
      var list = find(host.overlay.data.length ? host : null, function(item) {
        return item.positionViewAtIndex !== undefined && item.model !== undefined
      })
      verify(list, "result list")
      return list
    }

    function init() {
      // The runner puts the plugin in a directory with awkward characters.
      var component = Qt.createComponent("plugin%20%231%2050%25/Fzf.qml")
      compare(component.status, Component.Ready, component.errorString())
      host.overlay = component.createObject(host)
      verify(host.overlay)
      host.overlay.shell = shellComponent.createObject(host.overlay)
      Quickshell.launched = []

      // Park the pointer over the result area before any result exists.
      mouseMove(host, 500, 350)
      host.overlay.loadUserDirs('XDG_DOCUMENTS_DIR="$HOME/Documents"\nXDG_MUSIC_DIR="$HOME/Music"')
      host.overlay.loadLastField("")
      host.overlay.open("{}")
      tryVerify(function() { return host.Window.activeFocusItem && host.Window.activeFocusItem.cursorVisible })
    }

    function cleanup() {
      host.overlay.destroy()
      host.overlay = null
      wait(0)
    }

    function search() {
      keyClick(Qt.Key_R)
      compare(host.overlay.activeIndex, 0)
      var paths = []
      for (var i = 0; i < 60; i++) paths.push("report-" + i + ".txt\0")
      host.overlay.applyResults(host.overlay.searchGen, paths.join(""))
      settle()
    }

    // Let the window render, which is when Qt re-evaluates hover for items
    // that appeared or moved under a resting pointer.
    function settle() {
      wait(100)
    }

    function rowAt(y) {
      var list = resultList()
      var point = list.mapFromItem(host, 500, y)
      return list.indexAt(point.x, point.y + list.contentY)
    }

    function test_resultsUnderRestingPointerKeepFirstRowSelected() {
      search()
      verify(rowAt(350) > 0, "pointer must rest over a later row")
      compare(host.overlay.selectedIndex, 0)
    }

    function test_keyboardPagingIgnoresRestingPointer() {
      search()
      keyClick(Qt.Key_Down)
      settle()
      compare(host.overlay.selectedIndex, 1)
      for (var expected of [11, 21, 31]) {
        keyClick(Qt.Key_PageDown)
        settle()
        compare(host.overlay.selectedIndex, expected)
      }
      verify(resultList().contentY > 0, "paging must scroll the list")
    }

    function test_wheelScrollIgnoresRestingPointer() {
      search()
      mouseWheel(host, 500, 350, 0, -240)
      tryVerify(function() { return resultList().contentY > 0 })
      settle()
      compare(host.overlay.selectedIndex, 0)
    }

    function test_pointerMovementSelectsAndClickOpens() {
      search()
      mouseMove(host, 500, 352)
      mouseMove(host, 500, 400)
      var row = rowAt(400)
      verify(row > 0)
      compare(host.overlay.selectedIndex, row)

      mouseClick(host, 500, 400)
      compare(host.overlay.opened, false)
      compare(Quickshell.launched, [["xdg-open", "/home/test/Documents/report-" + row + ".txt"]])
    }

    function test_translationDirectoryIsADecodedPath() {
      var strings = null
      for (var i = 0; i < host.overlay.data.length; i++)
        if (host.overlay.data[i].directory !== undefined) strings = host.overlay.data[i]
      verify(strings, "translations")
      verify(String(strings.directory).endsWith("/plugin #1 50%/i18n"), strings.directory)
    }
  }
}
