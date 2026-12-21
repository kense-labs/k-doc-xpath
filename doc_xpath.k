namespace doc_xpath;

import std;

struct Cursor { offset: i64 = 0, depth: i64 = 0, names: u8[..63][32] = [default<u8[..63]>(); 32], root: bool = false }
struct Element { name: u8[..63] = "", kind: i64 = 0, start: i64 = 0, end: i64 = 0 }
inline fn name_ok(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 63 { return false; }
    for j in s.len { let c = s[j]; if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || (j > 0 && ((c >= '0' && c <= '9') || c == '-' || c == '.'))) { return false; } }
    return true;
}
fn next_element(c: Cursor&, s: const u8[:], e: Element&) -> bool {
    if c.offset < 0 || c.offset >= s.len { return false; }
    let pos = c.offset;
    if s[pos] != '<' {
        var end = pos; while end < s.len && s[end] != '<' { end += 1; }
        if c.depth == 0 && trim(s[pos..end]).len > 0 { return false; }
        e = Element { "", 3, pos, end }; c.offset = end; return true;
    }
    let a, b, ok = split_once(s[pos + 1..], '>'); if !ok || a.len == 0 { return false; }
    let close = a[0] == '/'; let empty = ends_with(a, "/");
    if close && empty { return false; }
    let name = trim(a[(if close { 1 } else { 0 })..(if empty { a.len - 1 } else { a.len })]);
    if !name_ok(name) { return false; }
    if close { if c.depth == 0 || c.names[c.depth - 1][..] != name { return false; } c.depth -= 1; }
    else {
        if c.depth >= 32 || (c.depth == 0 && c.root) { return false; }
        c.root = true; if !empty { c.names[c.depth] = name; c.depth += 1; }
    }
    c.offset = pos + a.len + 2; e = Element { name, if close { 2 } else if empty { 1 } else { 0 }, pos, c.offset }; return true;
}
inline fn complete(c: Cursor&, s: const u8[:]) -> bool { return c.offset == s.len && c.depth == 0 && c.root; }
inline fn xml_diagnostic(c: Cursor&) -> u8[>..] { return str("byte ", c.offset, " depth ", c.depth); }

fn select_path(s: const u8[:], p: const u8[:], out: u8[>..]&) -> bool {
    if p.len < 2 || p[0] != '/' { return false; }
    var c = Cursor { .. }; var e = Element { .. }; var start = -1; var level = -1; var end = -1;
    while next_element(c, s, e) {
        if start < 0 && (e.kind == 0 || e.kind == 1) {
            let n = c.depth + (if e.kind == 1 { 1 } else { 0 });
            var j = 0; var ok = true;
            for part in split(p[1..], '/') {
                if j >= n { ok = false; break; }
                if j < c.depth { if c.names[j][..] != part { ok = false; } }
                else if e.name[..] != part { ok = false; } j += 1; }
            if ok && j == n { start = e.start; level = n; if e.kind == 1 { end = e.end; } }
        }
        if start >= 0 && end < 0 && e.kind == 2 && c.depth == level - 1 { end = e.end; } }
    if !complete(c, s) || end < 0 { return false; }
    out.append(s[start..end]); return true;
}
inline fn xpath_diagnostic(path: const u8[:]) -> u8[>..] { return str("unresolved path ", path); }
