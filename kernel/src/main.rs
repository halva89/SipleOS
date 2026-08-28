#![no_std]
#![no_main]

mod modules {
    pub mod framebuffer;
}

use modules::framebuffer;

#[no_mangle]
pub extern "C" fn _start() -> ! {
    kmain()
}

#[no_mangle]
pub extern "C" fn kmain() -> ! {
    framebuffer::clear();

    framebuffer::println("SipleOS v0.1", 0x0F);
    framebuffer::println("", 0x07);
    framebuffer::ok("Bootloader 1 (MBR)");
    framebuffer::ok("Bootloader 2 (Long mode)");
    framebuffer::ok("Kernel initialization");
    framebuffer::ok("PS/2 driver");
    framebuffer::ok("Framebuffer");
    framebuffer::println("", 0x07);
    framebuffer::ok("SipleOS boot completed");
    framebuffer::println("", 0x07);
    framebuffer::print("splsh> ", 0x0B);

    loop {}
}

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    framebuffer::fail("Kernel panic");
    loop {}
}