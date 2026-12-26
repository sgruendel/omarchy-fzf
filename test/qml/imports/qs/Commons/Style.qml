pragma Singleton
import QtQuick

QtObject {
  readonly property int cornerRadius: 0
  readonly property int gapsOut: 10
  readonly property QtObject font: QtObject {
    property string menuFamily: "monospace"
    property int caption: 10
    property int body: 12
    property int title: 14
  }
  readonly property QtObject spacing: QtObject {
    property int panelPadding: 18
    property int controlPaddingX: 10
    property int controlPaddingY: 6
    property int md: 8
  }

  function space(px) { return px }
}
