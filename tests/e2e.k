import std;
import doc_xpath from "..";

fn main() {
    var out: u8[>..] = []; assert(doc_xpath::select_path("<x><a/><b><a>v</a></b></x>", "/x/b", out) && out[..] == "<b><a>v</a></b>");
    assert(!doc_xpath::select_path("<x><a/></bad>", "/x/a", out));
    assert(doc_xpath::exists("<x><a/><b><a>v</a></b></x>", "/x/b/a"));
    assert(!doc_xpath::exists("<x><a/></x>", "/x/z"));
    assert(doc_xpath::count_matches("<x><a/><a/></x>", "/x/a") == 2);
    var txt: u8[>..] = [];
    assert(doc_xpath::select_text("<x><b><a>hi</a></b></x>", "/x/b/a", txt) && txt == "hi");
    print("E2E OK");
}
