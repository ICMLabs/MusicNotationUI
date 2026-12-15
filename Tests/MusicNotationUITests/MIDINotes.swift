// Copyright (c) 2026 ICM Labs LLC. Licensed under the Apache License, Version 2.0.
//
// A small Standard MIDI File reader: every note-on as (track, onset in quarter notes, key). Foundation only.
import Foundation

struct MIDINote: Codable, Hashable, Comparable {
  var track: Int
  /// Onset in quarter notes from the start.
  var beat: Double
  var key: Int
  /// The MIDI channel, 0…15 (9 is drums).
  var channel: Int
  /// Onset in seconds, through the file's tempo changes.
  var seconds: Double

  static func < (a: MIDINote, b: MIDINote) -> Bool { (a.beat, a.key, a.track) < (b.beat, b.key, b.track) }

  /// Every note-on with a velocity above 0, in time order.
  static func read(_ data: Data) -> [MIDINote] {
    let bytes = [UInt8](data)
    func u32(_ i: Int) -> Int { Int(bytes[i]) << 24 | Int(bytes[i + 1]) << 16 | Int(bytes[i + 2]) << 8 | Int(bytes[i + 3]) }
    func u16(_ i: Int) -> Int { Int(bytes[i]) << 8 | Int(bytes[i + 1]) }
    guard bytes.count >= 14, bytes[0..<4] == [0x4D, 0x54, 0x68, 0x64] else { return [] }
    let division = max(u16(12), 1)
    var raw: [(track: Int, tick: Int, key: Int, channel: Int)] = []
    var tempos: [(tick: Int, microsPerQuarter: Int)] = []
    var i = 8 + u32(4)
    var track = 0
    while i + 8 <= bytes.count {
      let end = min(i + 8 + u32(i + 4), bytes.count)
      var p = i + 8, tick = 0, status: UInt8 = 0
      func varLen() -> Int {
        var value = 0
        while p < end { let b = bytes[p]; p += 1; value = value << 7 | Int(b & 0x7F); if b & 0x80 == 0 { break } }
        return value
      }
      while p < end {
        tick += varLen()
        guard p < end else { break }
        if bytes[p] & 0x80 != 0 { status = bytes[p]; p += 1 }
        switch status {
        case 0xFF:
          let type = bytes[p]
          p += 1
          let n = varLen()
          if type == 0x51, n == 3, p + 3 <= end {
            tempos.append((tick, Int(bytes[p]) << 16 | Int(bytes[p + 1]) << 8 | Int(bytes[p + 2])))
          }
          p += n
        case 0xF0, 0xF7: let n = varLen(); p += n
        default:
          let kind = status & 0xF0
          let size = kind == 0xC0 || kind == 0xD0 ? 1 : 2
          guard p + size <= end else { p = end; break }
          if kind == 0x90, bytes[p + 1] > 0 { raw.append((track, tick, Int(bytes[p]), Int(status & 0x0F))) }
          p += size
        }
      }
      i = end
      track += 1
    }
    // Seconds at a tick: sum the spans between tempo changes (120 bpm until the first).
    tempos.sort { $0.tick < $1.tick }
    func seconds(_ tick: Int) -> Double {
      var total = 0.0, lastTick = 0, micros = 500_000
      for tempo in tempos where tempo.tick < tick {
        total += Double(tempo.tick - lastTick) * Double(micros) / Double(division) / 1e6
        lastTick = tempo.tick
        micros = tempo.microsPerQuarter
      }
      return total + Double(tick - lastTick) * Double(micros) / Double(division) / 1e6
    }
    return raw.map {
      MIDINote(track: $0.track, beat: Double($0.tick) / Double(division), key: $0.key, channel: $0.channel,
               seconds: seconds($0.tick))
    }.sorted()
  }
}
