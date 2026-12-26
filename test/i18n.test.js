const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")

const root = path.join(__dirname, "..")
const i18n = path.join(root, "i18n")
const qml = fs.readFileSync(path.join(root, "Fzf.qml"), "utf8")
const english = JSON.parse(fs.readFileSync(path.join(i18n, "en.json"), "utf8"))

function placeholders(value) {
  return (value.match(/%\d/g) || []).sort()
}

test("every catalog key used by the overlay exists in English", () => {
  const used = new Set(qml.match(/"(?:search|dirs|hint)\.[A-Za-z]+"/g).map(key => key.slice(1, -1)))
  const defined = Object.keys(english).filter(key => !key.startsWith("dir."))

  assert.deepEqual([...used].sort(), defined.sort())
})

test("names every standard XDG user directory", () => {
  for (const key of ["desktop", "download", "templates", "publicshare", "documents", "music", "pictures", "videos"])
    assert.ok(english["dir." + key], `missing dir.${key}`)
})

test("binds no hardcoded display text", () => {
  assert.match(qml, /Commons\.Translations \{ id: strings; directory: Qt\.resolvedUrl\("i18n"\) \}/)
  assert.doesNotMatch(qml, /^\s*text: "/m)
  assert.doesNotMatch(qml, /action: "/)
})

test("translations only use known keys and keep their placeholders", () => {
  for (const file of fs.readdirSync(i18n)) {
    const catalog = JSON.parse(fs.readFileSync(path.join(i18n, file), "utf8"))
    for (const [key, value] of Object.entries(catalog)) {
      assert.ok(key in english, `${file}: unknown key ${key}`)
      assert.deepEqual(placeholders(value), placeholders(english[key]), `${file}: ${key}`)
    }
  }
})
