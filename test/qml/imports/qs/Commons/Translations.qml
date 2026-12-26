import QtQuick

// Returns keys, and exposes the directory the overlay asked for.
QtObject {
  property var directory: ""

  function t(key, fallback) { return fallback !== undefined ? fallback : key }
}
