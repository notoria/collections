#[derive(Copy, Clone)]
struct State([u64; 4]);

fn read(state: State) -> u64 {
    use std::num::Wrapping as W;

    let s = state.0;
    let n = (W(s[0]) + W(s[3])).0;
    let n = (n << 23) | (n >> (64 - 23));
    let n = (W(s[0]) + W(n)).0;
    n
}

fn next(state: State) -> State {
    let mut s = state.0;
    let t = s[1] << 17;
    s[2] ^= s[0];
    s[3] ^= s[1];
    s[1] ^= s[2];
    s[0] ^= s[3];

    s[2] ^= t;
    s[3] = (s[3] << 45) | (s[3] >> (64 - 45));
    State(s)
}

fn main() {
    use std::io::{self, Write};
    use std::fs;
    use std::os::fd::{AsRawFd,FromRawFd};

    let file = unsafe { fs::File::from_raw_fd(io::stdout().as_raw_fd()) };
    let mut writer = io::BufWriter::with_capacity(1 << 13, file);
    let mut state = State([1, 0, 0, 1]);
    loop {
        let n = read(state);
        // write!(io::stderr(), "{}\n", n).unwrap();
        writer.write(&n.to_ne_bytes()).unwrap();
        state = next(state)
    }
}
