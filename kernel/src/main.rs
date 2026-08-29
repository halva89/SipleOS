#![no_std]
#![no_main]

#[no_mangle]
pub extern "C" fn _start() -> ! {
    kmain()
}

#[no_mangle]
pub extern "C" fn kmain() -> ! {
    loop {}
}

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}