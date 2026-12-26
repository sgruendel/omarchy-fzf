const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const os = require("node:os")
const path = require("node:path")
const { spawnSync } = require("node:child_process")

const root = path.join(__dirname, "..")
const runner = ["/usr/lib/qt6/bin/qmltestrunner", "/usr/lib/x86_64-linux-gnu/qt6/bin/qmltestrunner"]
  .find(file => fs.existsSync(file))
// CI must run these tests; a local checkout without Qt's test runner may skip.
const skip = !runner && !process.env.CI ? "qmltestrunner (Qt 6) is not installed" : false

test("overlay behaves with a resting pointer and an awkward install path", { skip }, t => {
  assert.ok(runner, "qmltestrunner (Qt 6) is not installed")
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), "omarchy-fzf-qml-"))
  t.after(() => fs.rmSync(directory, { recursive: true, force: true }))

  fs.cpSync(path.join(root, "test/qml"), directory, { recursive: true })
  const plugin = path.join(directory, "plugin #1 50%")
  fs.mkdirSync(plugin)
  for (const file of fs.readdirSync(root).filter(name => name.endsWith(".js")))
    fs.copyFileSync(path.join(root, file), path.join(plugin, file))

  // Attached types cannot be stubbed in QML, so drop the layer-shell namespace
  // and its import.
  let qml = fs.readFileSync(path.join(root, "Fzf.qml"), "utf8")
  for (const line of [/^import Quickshell\.Wayland\n/m, /^\s*WlrLayershell\.namespace: .*\n/m]) {
    assert.match(qml, line)
    qml = qml.replace(line, "")
  }
  fs.writeFileSync(path.join(plugin, "Fzf.qml"), qml)

  // Prefer Omarchy's real gate over the stand-in when it is available.
  const gate = path.join(process.env.OMARCHY_PATH || "/usr/share/omarchy", "shell/Ui/PointerMoveGate.qml")
  if (fs.existsSync(gate))
    fs.copyFileSync(gate, path.join(directory, "imports/qs/Ui/PointerMoveGate.qml"))

  const result = spawnSync(runner, [
    "-import", path.join(directory, "imports"), "-input", path.join(directory, "tst_overlay.qml")
  ], {
    encoding: "utf8",
    timeout: 60000,
    env: { ...process.env, QT_QPA_PLATFORM: "offscreen", QT_QUICK_BACKEND: "software" }
  })
  assert.equal(result.status, 0, `${result.stdout}\n${result.stderr}`)
})
