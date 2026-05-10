#[derive(Copy, Clone)]
struct State([u64; 4]);

fn read(state: State) -> u64 {
    let s = state.0;
    s[3]
}

fn next(state: State) -> State {
    use std::num::Wrapping as W;

    fn rotl(m: u64, n: u64) -> u64 {
        (m << n) | (m >> (64 - n))
    }

    let mut s = state.0;
    let e = (W(s[0]) - W(rotl(s[1], 7))).0;
    s[0] = s[1] ^ rotl(s[2], 13);
    s[1] = (W(s[2]) + W(rotl(s[3], 37))).0;
    s[2] = (W(s[3]) + W(e)).0;
    s[3] = (W(e) + W(s[0])).0;

    State(s)
}

fn main() {
    use std::io::{self, Write};
    use std::fs;
    use std::os::fd::{AsRawFd,FromRawFd};

    let file = unsafe { fs::File::from_raw_fd(io::stdout().as_raw_fd()) };
    let mut writer = io::BufWriter::with_capacity(1 << 13, file);
    let seed = 0xdeadbeef;
    let mut state = {
        let mut s = State([0xf1ea5eed, seed, seed, seed]);
        for _ in 0..20 {
            s = next(s)
        }
        s
    };
    state = next(state);
    loop {
        let n = read(state);
        // write!(io::stderr(), "{}\n", n).unwrap();
        writer.write(&n.to_ne_bytes()).unwrap();
        state = next(state)
    }
}
