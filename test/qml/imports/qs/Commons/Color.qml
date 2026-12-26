pragma Singleton
import QtQuick

QtObject {
  readonly property QtObject menu: QtObject {
    property color background: "#202020"
    property color text: "#ffffff"
    property color border: "#808080"
    property color scrim: "#80000000"
    property color selectedBackground: "#404040"
    property color selectedText: "#00ffff"
  }
}
