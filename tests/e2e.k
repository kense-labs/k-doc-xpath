import std;
import doc_xpath from "..";

fn main() {
    var out: u8[>..] = []; assert(doc_xpath::select_path("<x><a/><b><a>v</a></b></x>", "/x/b", out) && out[..] == "<b><a>v</a></b>");
    assert(!doc_xpath::select_path("<x><a/></bad>", "/x/a", out));
    print("E2E OK");
}
