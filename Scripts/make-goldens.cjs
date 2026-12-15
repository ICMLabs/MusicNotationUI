// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// Writes the pinned SVG goldens the Swift tests compare JavaScriptCore against: the SAME
// bundle, run under Node. Usage: node Scripts/make-goldens.cjs
const fs = require('fs'), path = require('path')
const root = path.join(__dirname, '..')
const fixtures = path.join(root, 'Tests/MusicNotationEngineTests/Fixtures')
eval(fs.readFileSync(path.join(root, 'Sources/MusicNotationEngine/Resources/abcts.min.js'), 'utf8'))
{
  const mode = 'abcjs-strict'  // the only mode this package runs
  for (const f of fs.readdirSync(fixtures).filter((n) => n.endsWith('.abc')).sort()) {
    const r = JSON.parse(MNE.render(fs.readFileSync(path.join(fixtures, f), 'utf8'), {}))
    const out = path.join(fixtures, f.replace(/\.abc$/, `.${mode}.svg`))
    fs.writeFileSync(out, r.svg)
    console.log(mode, f, r.svg.length, 'bytes', r.notes.length, 'notes', r.systems.length, 'systems', r.warnings.length, 'warnings')
  }
}
