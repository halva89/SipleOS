use core::sync::atomic::{AtomicUsize, Ordering};

const VGA_BUF: *mut u8 = 0xB8000 as *mut u8;
const WIDTH: usize = 80;
const HEIGHT: usize = 25;
const TAB_SIZE: usize = 4;

static ROW: AtomicUsize = AtomicUsize::new(0);
static COL: AtomicUsize = AtomicUsize::new(0);

fn offset(row: usize, col: usize) -> usize {
    (row * WIDTH + col) * 2
}

fn putc_xy(row: usize, col: usize, c: u8, color: u8) {
    let off = offset(row, col);
    unsafe {
        core::ptr::write_volatile(VGA_BUF.add(off), c);
        core::ptr::write_volatile(VGA_BUF.add(off + 1), color);
    }
}

fn getc_xy(row: usize, col: usize) -> u16 {
    let off = offset(row, col);
    unsafe {
        let c = core::ptr::read_volatile(VGA_BUF.add(off));
        let color = core::ptr::read_volatile(VGA_BUF.add(off + 1));
        u16::from_le_bytes([c, color])
    }
}

fn scroll() {
    for row in 1..HEIGHT {
        for col in 0..WIDTH {
            let cell = getc_xy(row, col);
            let (c, color) = (cell as u8, (cell >> 8) as u8);
            putc_xy(row - 1, col, c, color);
        }
    }
    for col in 0..WIDTH {
        putc_xy(HEIGHT - 1, col, b' ', 0x07);
    }
}

fn putchar(c: u8, color: u8) {
    let mut row = ROW.load(Ordering::Relaxed);
    let mut col = COL.load(Ordering::Relaxed);

    match c {
        b'\n' => { col = 0; row += 1; }
        b'\t' => { col = (col + TAB_SIZE) & !(TAB_SIZE - 1); }
        b'\r' => { col = 0; }
        _ => {
            putc_xy(row, col, c, color);
            col += 1;
        }
    }

    if col >= WIDTH {
        col = 0;
        row += 1;
    }
    if row >= HEIGHT {
        scroll();
        row = HEIGHT - 1;
    }

    ROW.store(row, Ordering::Relaxed);
    COL.store(col, Ordering::Relaxed);
}

pub fn clear() {
    for row in 0..HEIGHT {
        for col in 0..WIDTH {
            putc_xy(row, col, b' ', 0x07);
        }
    }
    // дополнительно: выставить курсор VGA за пределы экрана
    unsafe {
        core::ptr::write_volatile(0x3D4 as *mut u8, 0x0E);   // Cursor High
        core::ptr::write_volatile(0x3D5 as *mut u8, 0xFF);
        core::ptr::write_volatile(0x3D4 as *mut u8, 0x0F);   // Cursor Low
        core::ptr::write_volatile(0x3D5 as *mut u8, 0xFF);
    }
    ROW.store(0, Ordering::Relaxed);
    COL.store(0, Ordering::Relaxed);
}

pub fn print(s: &str, color: u8) {
    for &b in s.as_bytes() {
        putchar(b, color);
    }
}

pub fn println(s: &str, color: u8) {
    print(s, color);
    putchar(b'\n', 0x07);
}

pub fn ok(msg: &str) {
    print("[  ", 0x07);
    print("OK", 0x0A);
    print("  ] ", 0x07);
    println(msg, 0x07);
}

pub fn fail(msg: &str) {
    print("[  ", 0x07);
    print("FAIL", 0x0C);
    print(" ] ", 0x07);
    println(msg, 0x07);
}

pub fn info(msg: &str) {
    print("[  ", 0x07);
    print("INFO", 0x0E);
    print(" ] ", 0x07);
    println(msg, 0x07);
}