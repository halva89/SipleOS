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
        VGA_BUF.add(off).write(c);
        VGA_BUF.add(off + 1).write(color);
    }
}

fn scroll() {
    unsafe {
        for row in 1..HEIGHT {
            for col in 0..WIDTH {
                let src = offset(row, col);
                let dst = offset(row - 1, col);
                VGA_BUF.add(dst).write(VGA_BUF.add(src).read());
                VGA_BUF.add(dst + 1).write(VGA_BUF.add(src + 1).read());
            }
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
    print("OK", 0x0A);       // зелёный
    print("  ] ", 0x07);
    println(msg, 0x07);
    // мигающий пробел
}

pub fn fail(msg: &str) {
    print("[  ", 0x07);
    print("FAIL", 0x0C);     // красный
    print(" ] ", 0x07);
    println(msg, 0x07);
}

pub fn info(msg: &str) {
    print("[  ", 0x07);
    print("INFO", 0x0E);     // жёлтый
    print(" ] ", 0x07);
    println(msg, 0x07);
}