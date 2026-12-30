unsafe extern "C" {
    fn abi_add(a: u64, b: u64) -> u64;
}

fn main() {
    assert_eq!(unsafe { abi_add(10, 20) }, 30);
    println!("PASS rust-to-c");
}
