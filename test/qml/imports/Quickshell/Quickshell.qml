pragma Singleton
import QtQuick

QtObject {
  property var launched: []

  function env(name) { return name === "HOME" ? "/home/test" : "" }
  function execDetached(command) { launched = launched.concat([command]) }
}
