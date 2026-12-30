use std::mem::{align_of, offset_of, size_of};

#[repr(C)]
struct AbiRegion {
    address: u64,
    length: u64,
    flags: u32,
    reserved: u32,
}

unsafe extern "C" {
    fn abi002_add(a: u64, b: u64) -> u64;
    fn abi002_sum_buffer(data: *const u8, n: usize, out: *mut u64) -> i32;
    fn abi002_region_validate(r: *const AbiRegion, limit: u64) -> i32;
}

fn main() {
    assert_eq!(size_of::<AbiRegion>(), 24);
    assert_eq!(align_of::<AbiRegion>(), 8);
    assert_eq!(
        (
            offset_of!(AbiRegion, address),
            offset_of!(AbiRegion, length),
            offset_of!(AbiRegion, flags),
            offset_of!(AbiRegion, reserved)
        ),
        (0, 8, 16, 20)
    );
    unsafe {
        assert_eq!(abi002_add(10, 20), 30);
        assert_eq!(abi002_add(u64::MAX, 1), 0);
        let mut result = 999u64;
        let input = [1u8, 2, 3, 255];
        assert_eq!(
            abi002_sum_buffer(input.as_ptr(), input.len(), &mut result),
            0
        );
        assert_eq!(result, 261);
        assert_eq!(abi002_sum_buffer(std::ptr::null(), 0, &mut result), 0);
        assert_eq!(result, 0);
        result = 777;
        assert_eq!(abi002_sum_buffer(std::ptr::null(), 1, &mut result), -1);
        assert_eq!(result, 777);
        assert_eq!(
            abi002_sum_buffer(input.as_ptr(), input.len(), std::ptr::null_mut()),
            -1
        );
        let ok = AbiRegion {
            address: 10,
            length: 20,
            flags: 0,
            reserved: 0,
        };
        assert_eq!(abi002_region_validate(&ok, 30), 0);
        assert_eq!(abi002_region_validate(&ok, 29), -1);
        let above = AbiRegion {
            address: 31,
            length: 0,
            flags: 0,
            reserved: 0,
        };
        assert_eq!(abi002_region_validate(&above, 30), -1);
        assert_eq!(abi002_region_validate(std::ptr::null(), 30), -1);
    }
    println!("PASS rust-c layout buffers region");
}
