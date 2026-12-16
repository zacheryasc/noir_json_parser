use json_parser::{JSONGeneric, KeyHashable};

// Select book[key] from either an object or a singleton array of objects.
// Both keys also occur at the root with different values.
fn main(text: str<56>, key: str<4>) -> pub [u8; 3] {
    let json: JSONGeneric<64, 6, 32, 17, 2> = JSONGeneric::parse_json_from_string(text);
    json.assert_no_duplicate_keys();
    let root = json.adapter_effective_root();
    let (has_book, _, book, _, _, _) = json.adapter_entry_under(root, "book".get_keyhash::<2>());
    assert(has_book);
    let (found, _, _, _, pointer, length) = json.adapter_entry_under(book, key.get_keyhash::<2>());
    assert(found);
    assert_eq(length, 3);
    json.adapter_value_bytes(pointer, length)
}
