const SERIAL_PORT: u16 = 0x3F8;

pub fn init() {
    unsafe {
        core::ptr::write_volatile((SERIAL_PORT + 1) as *mut u8, 0x00); // disable interrupts
        core::ptr::write_volatile((SERIAL_PORT + 3) as *mut u8, 0x80); // enable DLAB
        core::ptr::write_volatile(SERIAL_PORT as *mut u8, 0x01);       // baud low
        core::ptr::write_volatile((SERIAL_PORT + 1) as *mut u8, 0x00); // baud high
        core::ptr::write_volatile((SERIAL_PORT + 3) as *mut u8, 0x03); // 8N1
        core::ptr::write_volatile((SERIAL_PORT + 2) as *mut u8, 0xC7); // FIFO
        core::ptr::write_volatile((SERIAL_PORT + 4) as *mut u8, 0x0B); // DTR+RTS
    }
}

pub fn write_byte(b: u8) {
    unsafe {
        while (core::ptr::read_volatile((SERIAL_PORT + 5) as *mut u8) & 0x20) == 0 {}
        core::ptr::write_volatile(SERIAL_PORT as *mut u8, b);
    }
}

pub fn write(s: &str) {
    for &b in s.as_bytes() {
        write_byte(b);
    }
}

pub fn writeln(s: &str) {
    write(s);
    write_byte(b'\n');
}