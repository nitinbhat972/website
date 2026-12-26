---
title: "Printing Hello World in C without libc"
description: "Building a tiny C program on Linux without libc, from _start to a raw write syscall."
pubDate: 26-Dec-2026
readTime: "10 min"
---

Have you ever wondered who calls `main` in a C program? I hadn't, until I tried building one without libc. Today I'll walk through who calls it, what the real entry point is, and how to print Hello, World with nothing but syscalls.

## What is the entry point of a C program?

Most people think `main` is where a C program starts. It isn't. The entry point is `_start`, and `_start` calls `main` after setting up the C runtime.

You can see this yourself. Start with a simple Makefile that builds with `-nostdlib`, which tells the compiler to skip the standard library. Don't define `_start` yet:

```make
CC := cc
CFLAGS := -Wall -Wextra -Wpedantic -nostdlib

all: main.c
	$(CC) $(CFLAGS) -o main main.c
```

And a tiny program to build:

```c
// main.c
int main(void) {
  return 0;
}
```

Build it and the linker warns:

```sh
/usr/bin/ld: warning: cannot find entry symbol _start; defaulting to 0000000000001000
```

That warning is the linker telling you it can't find `_start`. In other words, `_start` is the entry point the linker expects, not `main`.

Add a `_start` function yourself and the warning goes away. Append it after `main`:

```c
// main.c
void _start(void) {
  main();
}
```

Now it compiles. But run it, and you get a segfault. Our program doesn't know how to make syscalls yet. That machinery came from the C runtime we just removed.

## Making the program use syscalls

We need a way to ask the kernel to do things for us. Every OS has syscalls for this, and Linux is no different. Start with the simplest one: exit.

### What is a syscall?

A syscall is how a userspace program asks the operating system kernel for services. Think of it like asking your parents to make you pizza because you can't use the kitchen yourself. The program can't do the task directly, so it asks the kernel to do it instead, whether that's reading files, writing to the terminal, or touching hardware.

## Using the exit syscall

For a program to exit cleanly we need Linux's `exit` syscall. Here it is in NASM assembly:

```asm
;; syscall.asm
section .text ;; .text section contains our source code
  global exit ;; Marking exit as a global symbol so C code can call it.

exit:
  ;; Move 60 into rax: the syscall number for exit.
  mov rax, 60

  ;; Move 0 into rdi: the exit status code.
  mov rdi, 0

  ;; Ask the kernel to switch to kernel mode,
  ;; run the syscall, and switch back to user mode.
  syscall
```

That's a complete example of calling the exit syscall. You could write this in C with inline assembly, but I'll keep assembly in its own file for clarity.

Now wire that up in C. Add the `extern` at the top, keep `main` as is, and call `exit` from `_start`:

```c
// main.c
// extern tells the compiler the symbol lives in another file;
// the linker resolves it at link time.
extern void exit(void);
--- snip ---
int main(void) {
  return 0;
}

void _start(void) {
  main();

  // exit is defined in syscall.asm.
  // It takes no arguments yet; we'll fix that soon.
  exit();
}
```

Now update the Makefile too. Build each file to an object first, then link with `ld` directly, since there is no libc to link against:

```make
CC := cc

CFLAGS := -nostdlib -fno-builtin -fno-stack-protector

all: build/main

build/main: build/main.o build/syscall.o
	ld build/main.o build/syscall.o -o build/main

build/main.o: main.c
	mkdir -p build
	$(CC) $(CFLAGS) -c main.c -o build/main.o

build/syscall.o: syscall.asm
	mkdir -p build
	nasm -f elf64 syscall.asm -o build/syscall.o

clean:
	rm -rf build

run: build/main
	./build/main
```

Run it with `make run`, or `./build/main` directly. We use NASM for the assembly file. Run it and you'll see nothing, as expected. Check the exit status with `echo $?` and you'll get 0, the value we put in `rdi`. Try changing it to 1 and watch the status change.

## Passing an argument to our exit function

Our exit function takes no arguments yet. Let's fix that by looking at how C and the Linux kernel pass arguments.

### C Function Calling Convention (System V AMD64 ABI)

| Argument | Register |
|---|---|
| 1st | RDI |
| 2nd | RSI |
| 3rd | RDX |
| 4th | RCX |
| 5th | R8 |
| 6th | R9 |
| 7th onwards | Stack |

Return value: RAX

### Linux x86-64 Syscall Convention

| Argument | Register |
|---|---|
| Syscall number | RAX |
| 1st | RDI |
| 2nd | RSI |
| 3rd | RDX |
| 4th | R10 |
| 5th | R8 |
| 6th | R9 |

Return value: RAX

Only the fourth argument differs, and exit needs just one argument. Conveniently, C passes that first argument in `rdi` for us, exactly where the kernel expects it. So we can delete the manual `mov rdi, 0`.

```asm
;; syscall.asm
exit:
  mov rax, 60

  ;; C fills rdi with its first argument when it calls us.
  ; mov rdi, 0 ;; no longer needed

  syscall
```

Now update `main.c`. Only the `extern` line and the call inside `_start` change:

```c
// main.c
extern void exit(int return_code);
--- snip ---
void _start(void) {
  // exit is defined in syscall.asm.
  // Passing an argument here puts it in rdi,
  // which syscall.asm then uses as the status code.
  exit(main());
}
```

With that, our exit function is complete. Now for the fun part: printing Hello, World.

## The write syscall

You can look up any syscall at <a href="https://syscall.sh/x64/" target="_blank" rel="noopener noreferrer">syscall.sh</a>. The one we need is `write`. Add it to the same assembly file, right after `exit`, and add `global write` at the top:

```asm
;; syscall.asm
  global write ;; Marking write as global too
--- snip ---
  syscall
  ;; No ret needed after exit: the kernel terminates the process,
  ;; so execution never returns here and falls into write below.

write:
  ;; write(int fd, const void *buf, size_t count)
  mov rax, 1 ;; 1 is the syscall number for write.

  ;; C calling write() fills these registers for us:
  ; mov rdi, 1 ;; fd: stdout
  ; mov rsi, buf ;; buf: the message
  ; mov rdx, count ;; count: length of the text to print
  syscall

  ;; Return to C. Without this ret there is no instruction
  ;; after syscall, so execution falls off the end and segfaults.
  ret
```

Now use it from C with the length hardcoded. Add the `extern` at the top and call `write` from `main`:

```c
// main.c
extern long write(int fd, const void *buf, int count);
--- snip ---
int main(void) {
  write(1, "Hello world\n", 12);
  return 0;
}
--- snip ---
void _start(void) {
  exit(main());
}
```

Notice we're hardcoding the length `12`, and using `int` for a count that should be `size_t`. Let's fix both.

First add the typedefs at the top of the file. On Linux x86-64, `size_t` is basically an unsigned long, and `ssize_t` is just a signed long:

```c
// main.c
typedef long ssize_t;
typedef unsigned long size_t;

extern ssize_t write(int fd, const void *buf, size_t count);
```

Everything else in the file stays the same.

Next, write a little `strlen` of our own to get the length of the string. Add it after the `write` declaration:

```c
// main.c
extern ssize_t write(int fd, const void *buf, size_t count);

size_t strlen(const char *s) {
  size_t len = 0;

  // C strings are null-terminated, so stop at '\0'.
  while (s[len] != '\0')
    len++;

  return len;
}

int main(void) {
```

Now update the call to use it inside `main`:

```c
// main.c
int main(void) {
  const char *msg = "Hello world\n";
  size_t msg_len = strlen(msg);

  write(1, msg, msg_len);

  return 0;
}
```

That's working output. Adding defines for file descriptors makes it cleaner. Add them after the typedefs.

Finally, wrap it in a small helper. Add `print` after `strlen`, and replace the three lines in `main` with one call. The relevant parts of `main.c` become:

```c
// main.c
// Returns the number of bytes written on success,
// or -1 on error. Keeping it simple for now.
ssize_t print(const char *s) {
  size_t slen = strlen(s);
  size_t bytes_written = write(FD_STDOUT, s, slen);

  // -1 on error, byte count on success.
  return bytes_written < 0 ? -1 : bytes_written;
}

int main(void) {
  print("Hello world\n");

  return 0;
}
```

## Wrap-up

I think it's pretty cool that we can do this at all. I really like working with Linux syscalls and assembly, and writing this made both click a little more.

You could use inline assembly directly in C, even extended asm, but I wanted to keep it simple.

Our `print` function just prints text; it has no formatting support.

Maybe I'll make a part 2 where we add that.
