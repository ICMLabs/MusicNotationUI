// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// The one JavaScript surface the Swift engine calls. Bundled with abcts's own `src`
// by Scripts/build-engine.sh; nothing here re-implements engraving or audio.
import { parse } from './src/parser/parser.js'
import { layout } from './src/renderer/layout.js'
import { toSVG } from './src/renderer/svg.js'
import { flattenAudio } from './src/audio/flatten.js'
import { meterOf } from './src/audio/timing.js'
import { midiFile } from './src/audio/midi-file.js'
import { setTextMeasurer } from './src/renderer/text-measure.js'
import { STAFF_SPACE_PX, STEP_PX } from './src/renderer/abcjs-constants.js'

/**
 * abcjs's `staffwidth` render parameter: the music's width in pixels. 670 is the width every abcjs golden is
 * drawn at (`dump-svg.js`), and the page is that plus abcjs's 15px padding either side.
 */
const STAFF_WIDTH_PX = 670
const PAGE_PADDING_PX = 15

/** This package runs abcts in abcjs-strict only, so it draws and plays what abcjs 6.7.3 does. */
const MODE = 'abcjs-strict'

/** A tune without `Q:` plays at 120 quarter notes a minute. */
const QUARTERS_PER_MINUTE = 120

/** The rests `withBarRestsInTheirOwnMeter` replaced, by the rest as drawn: element timings are kept by event. */
const playedAs = new WeakMap<object, object>()

/**
 * Different from abcjs on purpose: it plays every whole-bar rest (`Z`) as long as the tune's FIRST bar, so after a
 * time signature change that voice falls out of step. Here the rest counts as many first bars as fill its own.
 */
function withBarRestsInTheirOwnMeter(score: any): any {
  const length = (m: any): number => m.numerator / m.denominator
  const first = length(meterOf(score))
  const voices = score.voices.map((voice: any) => {
    let bar = score.meter === null ? first : length(score.meter)
    const measures = voice.measures.map((measure: any) => {
      if (measure.meterChange !== null) bar = length(measure.meterChange)
      if (bar === first) return measure
      const events = measure.events.map((event: any) => {
        if (event.type !== 'rest' || !(event.measureCount > 0)) return event
        const played = { ...event, measureCount: (event.measureCount * bar) / first }
        playedAs.set(event, played)
        return played
      })
      return { ...measure, events }
    })
    return { ...voice, measures }
  })
  return { ...score, voices }
}

/**
 * The score the audio is made from: a tune without a tempo gets `Q:1/4=120`. Given to the audio calls only, so
 * nothing is drawn for it. (abcts's `defaultQpm` option is not enough: it counts in the meter's beat, and the
 * MIDI writer's x/8 tempo rule re-reads the tune's own tempo, defaulting to 180.)
 */
function forAudio(written: any): any {
  const score = withBarRestsInTheirOwnMeter(written)
  if (score.tempo && score.tempo.bpm) return score
  return { ...score, tempo: { beatUnit: { numerator: 1, denominator: 4 }, bpm: QUARTERS_PER_MINUTE, text: null } }
}

/** What the Swift side passes: `transpose` moves drawing and sound; the rest are sound only. */
interface Options {
  transpose?: number
  /** Semitones for the sound alone (abcts `midiTranspose`): the drawing does not move. */
  soundTranspose?: number
  /** Voices to play silently, by `V:` id; a voice's overlays (`&`) go with it. */
  silentVoices?: string[]
  /** One bar of clicks before the music. */
  countIn?: boolean
  /** Measure text in its own font, as abcjs does in a browser, instead of with the tables of abcjs's own fonts. */
  measuresText?: boolean
}

/** GM side stick, on the drum channel, which the sound transpose never moves. */
const COUNT_IN_PITCH = 37
const COUNT_IN_VELOCITY = 100

/** The meter the count-in is cut to (abcts counts in the tune's last meter); 4/4 when there is none. */
function countInBeats(score: any): number {
  const m = score.meter
  const num = m?.numerator ?? 4, den = m?.denominator ?? 4
  // Compound x/8 meters count in dotted quarters.
  return den === 8 && num % 3 === 0 && num > 3 ? num / 3 : num
}

/**
 * The score and abcts audio options for the sound-only settings. The count-in is abcts's `drumIntro` (rest bars
 * spliced before the music) with a click pattern written as the tune's own `%%MIDI drum` (numbers, which the
 * host `drum` option would write as strings) and `drumOff`, so the clicks stop when the music starts.
 */
function forSound(score: any, o: Options): { score: any; options: any } {
  const options: any = {}
  if (o.soundTranspose) options.midiTranspose = o.soundTranspose
  let audio = forAudio(score)
  if (o.silentVoices && o.silentVoices.length > 0) {
    // abcts's `voicesOff` counts tracks staff by staff in `%%score` order, overlays after their staff, so the
    // ids are mapped through the flattener's own list rather than the `V:` order.
    const silent = o.silentVoices
    const ids: string[] = flattenAudio(audio, {} as any).voiceIds ?? []
    options.voicesOff = ids.flatMap((id, i) => (silent.includes(id.split('&')[0] as string) ? [i] : []))
  }
  if (o.countIn) {
    const n = countInBeats(score)
    const drum = ['d'.repeat(n), ...Array(n).fill(COUNT_IN_PITCH), ...Array(n).fill(COUNT_IN_VELOCITY)]
    audio = { ...audio, midi: { ...(audio.midi ?? {}), drum, drumon: [] } }
    options.drumIntro = 1
    options.drumOff = true
  }
  return { score: audio, options }
}

/** The earliest onset of any drawn element, in milliseconds. */
function firstOnsetMs(flat: any): number {
  let first = Infinity
  for (const t of flat.elementTimings.values()) for (const ms of t.milliseconds) first = Math.min(first, ms)
  return first === Infinity ? 0 : first
}

/** A text's size from the Swift side's `__measureText`; blank text has none, as in abcjs. */
function measured(text: string, font: { size: number; family: string; weight?: string; style?: string }) {
  if (/^\s*$/.test(text)) return { width: 0, height: 0 }
  const [width, height] = (globalThis as any).__measureText(text, font.size, font.family, font.weight ?? '', font.style ?? '')
  return { width, height }
}

function parsed(abc: string, o: Options) {
  const r = parse(abc, { mode: MODE, visualTranspose: o.transpose || 0 } as any)
  const score = r.scores[0]
  if (score === undefined) throw new Error('no tune found')
  const warnings = (r as any).warnings ?? []
  return { score, warnings: warnings.map((w: any) => String(w.message ?? w)) }
}

;(globalThis as any).MNE = {
  /** SVG plus everything the view needs from the same layout: system bands and the note map. */
  render(abc: string, o: Options) {
    setTextMeasurer(o.measuresText ? measured : null)
    const { score, warnings } = parsed(abc, o)
    // abcjs's own SVG: the same layout and emitter options abcts's `renderAbc` passes for
    // `{staffwidth: 670}`, so the bytes are abcjs's (pixels, `abcjs` classes, its page frame).
    const lay = layout(score, { mode: MODE, systemWidth: STAFF_WIDTH_PX + 2 * PAGE_PADDING_PX, staffWidthPx: STAFF_WIDTH_PX } as any)
    const title = score.metadata.titles[0]
    const svg = toSVG(lay, {
      mode: MODE, staffSpace: STAFF_SPACE_PX, classes: 'abcjs',
      // abcjs's aria-label concatenates the title, so a rich title reads `[object Object],…` (compat's `ariaTitle`).
      ...(title === undefined ? {} : { title: typeof title === 'string' ? title : title.map(() => '[object Object]').join(',') }),
    } as any)
    const flat = flattenAudio(forAudio(score), {} as any)
    const timings = flat.elementTimings
    // Where the tune ends, in ms: the flattener's total is in whole notes at the opening tempo, the same unit as
    // every onset's `wholeNotes`.
    let msPerWhole = (4 * 60000) / QUARTERS_PER_MINUTE
    for (const t of timings.values()) t.wholeNotes.forEach((w: number, i: number) => { if (w > 0) msPerWhole = (t.milliseconds[i] as number) / w })
    const endMs = flat.totalDuration * msPerWhole
    const systems: { top: number; bottom: number }[] = []
    const notes: any[] = []
    lay.systems.forEach((sys: any, systemIndex: number) => {
      const first = sys.staves[0], last = sys.staves[sys.staves.length - 1]
      if (first === undefined) return
      const top = first.absoluteY - sys.firstTopPitch * STEP_PX
      const bottom = last.absoluteY - sys.lastBottomPitch * STEP_PX
      systems.push({ top, bottom })
      sys.staves.forEach((staff: any, staffIndex: number) => {
        staff.voices.forEach((voice: any[], voiceIndex: number) => {
          for (const el of voice) {
            if (el.type !== 'note' || el.sourceEvent === undefined) continue
            const ev = el.sourceEvent
            const range = el.sourceRange ?? ev.sourceRange
            const ms = [...(timings.get(playedAs.get(ev) ?? ev)?.milliseconds ?? [])]
            notes.push({
              x: el.x, y: top, w: (el.rodWidth ?? el.width) + (el.ledgerExtra ?? 0), h: bottom - top,
              system: systemIndex, staff: staffIndex, voice: voiceIndex,
              startChar: range?.start ?? -1, endChar: range?.end ?? -1,
              ms, durationMs: 0,
              rest: ev.type === 'rest',
            })
          }
        })
      })
    })
    // A note lasts until the next onset in its own voice, as abcjs's timing events do; this follows every tempo
    // change and every repeat. The voice's last note lasts until the tune's end.
    const onsets = new Map<string, number[]>()
    for (const n of notes) {
      const key = `${n.staff}:${n.voice}`
      onsets.set(key, [...(onsets.get(key) ?? []), ...n.ms])
    }
    for (const list of onsets.values()) list.sort((a, b) => a - b)
    for (const n of notes) {
      const first = n.ms[0]
      if (first === undefined) continue
      const next = (onsets.get(`${n.staff}:${n.voice}`) as number[]).find((t) => t > first)
      n.durationMs = (next ?? Math.max(endMs, first)) - first
    }
    return JSON.stringify({ svg, systems, notes, warnings })
  },

  /** abcts's MIDI file, still as abcjs's percent-encoded `data:audio/midi,` string. */
  midi(abc: string, o: Options) {
    const sound = forSound(parsed(abc, o).score, o)
    return midiFile(sound.score, sound.options)
  },

  /** How much later the music starts with these options than without: the count-in, in milliseconds. */
  leadInMs(abc: string, o: Options) {
    const { score } = parsed(abc, o)
    const sound = forSound(score, o)
    return String(firstOnsetMs(flattenAudio(sound.score, sound.options)) - firstOnsetMs(flattenAudio(forAudio(score), {} as any)))
  },

  /** Sounding note events: pitch, start and duration in whole notes, per track. */
  events(abc: string, o: Options) {
    const sound = forSound(parsed(abc, o).score, o)
    const flat = flattenAudio(sound.score, sound.options)
    const notes = flat.tracks.flatMap((t: any, track: number) =>
      t.filter((e: any) => e.cmd === 'note').map((e: any) => ({
        track, pitch: e.pitch, start: e.start, duration: e.duration, volume: e.volume ?? 0, instrument: e.instrument ?? 0,
      })))
    return JSON.stringify({ tempo: flat.tempo, notes })
  },
}
