# The car in real Rattle

The rest of this repo uses AnTT, Rattle's proof checker, on a model of a car. This folder has a small program in Rattle itself, compiled and run on a Mac with an Apple M5 chip.

Rattle's own [instructions](https://github.com/anthropics/rattle/blob/main/rattle/README.md#building-from-source) ask for x86-64 Linux, 32 GB of memory and four to six hours to build the full compiler. For a small program there is a shorter way: a slow compiler that runs inside AnTT, called [stage 0](https://github.com/anthropics/rattle/blob/main/rattle/reference/stage0/README.md). It needs neither the x86 machine nor the 32 GB.

![Replay of a Mac terminal, one command at a time: docker is not found, then the build finishes in 318.8 seconds, the car is compiled, and the answer is 42](../gifs/real-rattle-on-my-mac.gif)

## What it does

[`app/main.rt`](app/main.rt) asks if a car at 60 km/h may go 10 faster, and then 200 faster, with a limit of 80. It returns 42 only if the first is allowed and the second is refused.

## Run it

You need [Docker](https://www.docker.com/products/docker-desktop/) with about 8 GB of memory. From this folder:

```sh
docker build -t rattle-car .
docker run --rm -v "$PWD:/work" rattle-car
docker run --rm --network none --platform linux/amd64 -v "$PWD/car:/car:ro" alpine /car
echo $?
```

The first command builds AnTT, which took about 5 minutes on the M5. The second compiles `app/main.rt` into the file `car`, in under 12 minutes. It prints many lines that begin with `skipped`, which are parts of Rattle's library that this compiler can't handle and the car doesn't use. The third runs the car, and the last should print `42`.

Docker calls 42 a "container error", because it is not 0. Here it is the right answer.

If your Mac says `command not found: docker`, run this first:

```sh
export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"
```

## What this does not show

**Nothing here is proven.** Stage 0 reads the `requires` line but does not check it. It also skips other checks that the full compiler makes, such as the one for borrows. So this compiles and runs Rattle, and it verifies nothing. The proofs are in [`../proofs`](../proofs), about a model of the car and not about this program.

It works only for small programs that need nothing but Rattle's `core` library. There is no `println!`, so the answer is the exit status.
