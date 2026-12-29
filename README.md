# rattle-parked-car

**This car is mathematically proven safe. It never left the parking.**

![An orange car sleeps in the parking. A certificate says "Speed never crosses 80", proven. Reached home: no.](gifs/parked-car.gif)

## What is this repo?

A small experiment on one question: *if code is proven correct, is it really correct?*

There are three toy self-driving cars and three rules. A proof checker checks each car against the rules for every possible trip, and not only the few we think of in tests.

- **Parked car**: never moves, so it never breaks the speed limit.
- **Jugaad car** (*jugaad* = a clever hack that somehow works): also never moves. It moves the "home" pin to where it is standing.
- **Honest car**: goes home, at 60.

## Why?

A proof only checks the rule you wrote. It says nothing about the rule you forgot. This matters more when AI writes both the code and the proof, because then the rules are the part which people must review.

## Which car passes what?

| | 1. Speed never crosses 80 | 2. Car reaches home | 3. Home does not move |
|---|---|---|---|
| Parked car | ✅ proven | ❌ proven to break it | not checked |
| Jugaad car | ✅ proven | ✅ proven | ❌ proven to break it |
| Honest car | ✅ proven | ✅ proven | ✅ proven |

![The home pin slides from the house to the parked car, and "Reached home" changes from no to yes](gifs/jugaad-car.gif)

## The overflow

`rust-overflow/` has a normal Rust check, `speed + extra <= 80`, with three passing tests. The speed is stored in a `u8`, which holds only 0 to 255. At 60 km/h, a request for 200 more becomes 260, wraps around to 4, and gets approved.

![Terminal replay: three tests pass, then adding 200 km/h at 60 km/h is approved](gifs/overflow-on-my-mac.gif)

When the proof checker is asked to prove that this check is safe, it refuses and finds its own example:

```text
speed = 80, extra = 176, (speed + extra) % 256 = 0
```

Checking `extra <= 80 - speed` instead is safe, and that is proven in [`Overflow.antt`](proofs/src/Overflow.antt).

## What is Rattle, and what is AnTT?

[Rattle](https://github.com/anthropics/rattle) is a Rust-like language from Anthropic, where functions carry contracts and a verified build fails if they are not proven. [AnTT](https://github.com/anthropics/rattle/tree/main/antt) (say it like "ant") is the proof checker behind it.

The proofs here use **only AnTT**, on a small model of a car. They are not about a compiled Rattle program.

There is also one small program in Rattle itself, in [`real-rattle/`](real-rattle). It was compiled and run on a Mac through Docker, without the 32 GB machine that the full compiler needs. It runs, but nothing about it is proven.

## How to run it

You need git, [Rust](https://rustup.rs), a C compiler and about 9 GB of memory to build AnTT.

```sh
git clone https://github.com/me-shadab/rattle-parked-car.git
cd rattle-parked-car
git clone --depth 1 https://github.com/anthropics/rattle.git
(cd rattle/antt && cargo build --release -p antt)
./run.sh
```

You should see `proofs/` accepted, both claims in `proofs-rejected/` refused **as expected**, and the Rust version approving 60 + 200.

AnTT's authors have mainly tested it on x86-64 Linux. It also works on a Mac with an Apple M5 chip, where the build took 7 minutes, and on ARM Linux with stable Rust 1.100.1. If the pinned nightly Rust does not download, put `RUSTUP_TOOLCHAIN=stable` before `cargo build`. Checked against Rattle commit `3237c14`.

## Where to look

- [`proofs/src/Lib.antt`](proofs/src/Lib.antt): the three rules, the three cars and their proofs. Start here.
- [`proofs/src/Overflow.antt`](proofs/src/Overflow.antt): the safe version of the speed check.
- [`proofs-rejected/`](proofs-rejected): two wrong claims which AnTT must refuse.
- [`rust-overflow/src/main.rs`](rust-overflow/src/main.rs): the overflow in plain Rust.
- [`real-rattle/`](real-rattle): the speed check in Rattle itself, with Docker.

Want the same idea with money? See [rattle-kanjoos-refund](https://github.com/me-shadab/rattle-kanjoos-refund), where a proven refund pays ₹0.

## Challenge

Can you write a fourth car which passes all three rules, and still nobody would want to sit in it? Open an issue with your answer 🙂

## Please do not put this in a real car

This is only for learning. The model knows a position, a home and a top speed, and nothing about roads, people or brakes. Rattle and AnTT are research previews too, with known holes and no security audit.
