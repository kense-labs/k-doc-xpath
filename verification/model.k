import std;
import doc_xpath from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { let item = str("<a", i / 8, "/>"); let s = str("<r>", item, "</r>"); let p = str("/r/a", i % 8);
        var out: u8[>..] = []; let ok = doc_xpath::select_path(s, p, out);
        law(i, i / 8 == i % 8, ok, if ok { out[..] == item[..] } else { out.len == 0 }); }
}
