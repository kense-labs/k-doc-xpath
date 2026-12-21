namespace doc_xpath;

import std;

let XML_NAME_LUT: u8[256] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0,
    0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 3,
    0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
];

struct Cursor { offset: i64 = 0, depth: i64 = 0, names: u8[..63][32] = [default<u8[..63]>(); 32], root: bool = false }
struct Element { name: u8[..63] = "", kind: i64 = 0, start: i64 = 0, end: i64 = 0 }

inline fn name_ok(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 63 || (XML_NAME_LUT[s[0] as i64] & 2) == 0 { return false; }
    for j in 1..s.len { if XML_NAME_LUT[s[j] as i64] == 0 { return false; } }
    return true;
}

inline fn next_element(c: Cursor&, s: const u8[:], e: Element&) -> bool {
    let sn = s.len;
    if c.offset < 0 || c.offset >= sn { return false; }
    let pos = c.offset;
    if s[pos] != '<' {
        var end = pos; while end < sn && s[end] != '<' { end += 1; }
        if c.depth == 0 && trim(s[pos..end]).len > 0 { return false; }
        e = Element { "", 3, pos, end }; c.offset = end; return true;
    }
    var gt = pos + 1; while gt < sn && s[gt] != '>' { gt += 1; }
    if gt >= sn || gt == pos + 1 { return false; }
    let a = s[pos + 1..gt];
    let close = a[0] == '/'; let empty = a[a.len - 1] == '/';
    if close && empty { return false; }
    let name = trim(a[(if close { 1 } else { 0 })..(if empty { a.len - 1 } else { a.len })]);
    if !name_ok(name) { return false; }
    if close { if c.depth == 0 || c.names[c.depth - 1][..] != name { return false; } c.depth -= 1; }
    else {
        if c.depth >= 32 || (c.depth == 0 && c.root) { return false; }
        c.root = true; if !empty { c.names[c.depth & 31] = name; c.depth += 1; }
    }
    c.offset = gt + 1; e = Element { name, if close { 2 } else if empty { 1 } else { 0 }, pos, c.offset }; return true;
}

inline fn complete(c: Cursor&, s: const u8[:]) -> bool { return c.offset == s.len && c.depth == 0 && c.root; }
inline fn xml_diagnostic(c: Cursor&) -> u8[>..] { return str("byte ", c.offset, " depth ", c.depth); }
inline fn xpath_diagnostic(path: const u8[:]) -> u8[>..] { return str("unresolved path ", path); }

inline fn parse_segments(p: const u8[:], starts: i64[32]&, ends: i64[32]&) -> i64 {
    if p.len < 2 || p[0] != '/' { return 0; }
    var count: i64 = 0;
    var i: i64 = 1;
    let pn = p.len;
    while i <= pn {
        if count >= 32 { return 0; }
        let st = i;
        while i < pn && p[i] != '/' { i += 1; }
        starts[count] = st;
        ends[count] = i;
        count += 1;
        if i >= pn { break; }
        i += 1;
    }
    return count;
}

inline fn path_matches(c: const Cursor&, e: const Element&, p: const u8[:], starts: const i64[32]&, ends: const i64[32]&, segs: i64) -> bool {
    let n = c.depth + (if e.kind == 1 { 1 } else { 0 });
    if n != segs { return false; }
    for j in 0..segs {
        let part = p[starts[j]..ends[j]];
        if j < c.depth { if c.names[j][..] != part { return false; } }
        else if e.name[..] != part { return false; }
    }
    return true;
}

fn select_path(s: const u8[:], p: const u8[:], out: u8[>..]&) -> bool {
    var starts: i64[32] = [0; 32]; var ends: i64[32] = [0; 32];
    let segs = parse_segments(p, starts, ends);
    if segs == 0 { return false; }
    var c = Cursor { .. }; var e = Element { .. }; var start = -1; var level = -1; var end = -1;
    while next_element(c, s, e) {
        if start < 0 && (e.kind == 0 || e.kind == 1) {
            if path_matches(c, e, p, starts, ends, segs) {
                start = e.start; level = segs; if e.kind == 1 { end = e.end; }
            }
        }
        if start >= 0 && end < 0 && e.kind == 2 && c.depth == level - 1 { end = e.end; }
    }
    if !complete(c, s) || end < 0 { return false; }
    out.append(s[start..end]); return true;
}

fn exists(s: const u8[:], p: const u8[:]) -> bool {
    var starts: i64[32] = [0; 32]; var ends: i64[32] = [0; 32];
    let segs = parse_segments(p, starts, ends);
    if segs == 0 { return false; }
    var c = Cursor { .. }; var e = Element { .. }; var found = false;
    while next_element(c, s, e) {
        if !found && (e.kind == 0 || e.kind == 1) && path_matches(c, e, p, starts, ends, segs) { found = true; }
    }
    return complete(c, s) && found;
}

fn count_matches(s: const u8[:], p: const u8[:]) -> i64 {
    var starts: i64[32] = [0; 32]; var ends: i64[32] = [0; 32];
    let segs = parse_segments(p, starts, ends);
    if segs == 0 { return -1; }
    var c = Cursor { .. }; var e = Element { .. }; var cnt: i64 = 0;
    while next_element(c, s, e) {
        if (e.kind == 0 || e.kind == 1) && path_matches(c, e, p, starts, ends, segs) { cnt += 1; }
    }
    return if complete(c, s) { cnt } else { -1 };
}

fn select_text(s: const u8[:], p: const u8[:], out: u8[>..]&) -> bool {
    var starts: i64[32] = [0; 32]; var ends: i64[32] = [0; 32];
    let segs = parse_segments(p, starts, ends);
    if segs == 0 { return false; }
    var c = Cursor { .. }; var e = Element { .. };
    var capturing = false; var done = false; var level = -1;
    let mark = out.len;
    while next_element(c, s, e) {
        if !capturing && !done && (e.kind == 0 || e.kind == 1) && path_matches(c, e, p, starts, ends, segs) {
            if e.kind == 1 { done = true; }
            else { capturing = true; level = segs; }
        } else if capturing {
            if e.kind == 3 { out.append(s[e.start..e.end]); }
            else if e.kind == 2 && c.depth == level - 1 { capturing = false; done = true; }
        }
    }
    if !complete(c, s) || !done { out.resize(mark); return false; }
    return true;
}
