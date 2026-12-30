#[repr(C)]
pub struct AbiRegion {
    pub address: u64,
    pub length: u64,
    pub flags: u32,
    pub reserved: u32,
}

#[unsafe(no_mangle)]
pub extern "C" fn abi002_rust_add(a: u64, b: u64) -> u64 {
    a.wrapping_add(b)
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn abi002_rust_sum(data: *const u8, n: usize, out: *mut u64) -> i32 {
    if out.is_null() || (data.is_null() && n > 0) {
        return -1;
    }
    let mut sum = 0u64;
    if n > 0 {
        // SAFETY: C ABI contract requires a readable buffer of n bytes.
        let bytes = unsafe { std::slice::from_raw_parts(data, n) };
        for &b in bytes {
            match sum.checked_add(b as u64) {
                Some(x) => sum = x,
                None => return -1,
            }
        }
    }
    unsafe { *out = sum };
    0
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn abi002_rust_region(r: *const AbiRegion, limit: u64) -> i32 {
    if r.is_null() {
        return -1;
    }
    let r = unsafe { &*r };
    if r.address > limit || r.length > limit - r.address {
        -1
    } else {
        0
    }
}
