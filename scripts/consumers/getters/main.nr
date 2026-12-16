// A concrete instantiation of the parser, so the compiler has something to monomorphise.
//
// The `bug:` lint -- "Brillig function call isn't properly covered by a manual
// constraint" -- runs during compilation, on monomorphised code. A library has no
// `main` and nothing concrete to compile, so `nargo check` and `nargo test` never
// reach it. This package is what gives the lint something to look at.
//
// Exercises the parse, the key map, the sort, and one getter of each kind, since the
// lint is per-call-site and only sees the sites a compilation reaches.
fn main(text: [u8; 256], key: [u8; 6]) -> pub [u64; 6] {
    let json: json_parser::JSONGeneric<256, 12, 64, 33, 2> =
        json_parser::JSONGeneric::parse_json(text);
    json.assert_no_duplicate_keys();

    let user_key = BoundedVec::from_parts(key, 4);
    let s: BoundedVec<u8, 31> = json.get_string_unchecked(user_key);
    let n = json.get_number_unchecked("amount".as_bytes());
    let lit = json.get_literal_unchecked("flag".as_bytes());
    let v: json_parser::JSONValue<31> = json.get_value(user_key).unwrap();
    let arr = json.get_array_unchecked("list".as_bytes());
    let first: json_parser::JSONValue<31> = arr.get_value_from_array_unchecked(0);

    // The fixture's user is an unescaped three-byte string. Check both access paths.
    assert(v.is_string() & (s.len() == 3));
    assert_eq(s, v.value);
    assert(first.is_number() & (first.value.len() == 1));
    [
        n,
        lit.to_bool() as u64,
        s.get(0) as u64,
        s.get(1) as u64,
        s.get(2) as u64,
        first.value.get(0) as u64,
    ]
}
