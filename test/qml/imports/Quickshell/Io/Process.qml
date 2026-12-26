import QtQuick

// Never runs anything: tests feed results to the overlay directly.
QtObject {
  property var command: []
  property bool running: false
  property QtObject stdout: null
  property QtObject stderr: null
  signal exited(int exitCode)

  function exec(newCommand) { command = newCommand }
}
