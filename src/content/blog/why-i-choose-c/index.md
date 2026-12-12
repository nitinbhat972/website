---
title: "Why I choose C"
description: "Why C fits how I like to build software"
pubDate: 12-Dec-2026
---

Why use C today? That is what this post is about.

This is only my second blog post, so writing still feels strange. I don't have much experience with it yet, but I'm enjoying it.

## What is C?

A programming language lets us tell a computer what to do. C is one of these languages. `Dennis Ritchie` developed it at Bell Labs. The first version appeared in 1972, so C is more than fifty years old now.

C is statically typed, so you declare the types of variables, function parameters, and return values, and the compiler checks them before the program runs. It is compiled too: the source code becomes a program before you run it.

## Why people think C is hard

People often call C difficult because of pointers, manual memory management, and how much detail it exposes. Those same things are also why I like it.

Once those ideas start to make sense, C feels predictable. You can see where memory comes from and when values are copied or changed. It takes practice, but the rules are small enough to learn.

## Where is C used?

C still turns up in operating systems, firmware, embedded devices, command-line tools, and libraries. Your phone, laptop, car, or washing machine may have C inside. It earns its place when a program has little memory to spare or needs direct access to hardware.

Embedded systems are a big reason. C has broad compiler support, uses resources predictably, and runs on many different platforms.

## C standards

C has versions too, usually called standards. A standard describes the language, its library, and its headers, and compilers can be slow to support a new one, so checking support still matters.

C23 is the current C standard, adopted in 2024. One feature I like is `#embed`: it can include binary data in a program, so you could package an image with a program without a separate conversion step.

C23 also adds `bool`, `true`, and `false` as language keywords. Before C23, C code commonly included `<stdbool.h>` to use those names.

C99 was another important release. It added features that made everyday C code more pleasant while keeping the language small. A few I still use or find interesting:

### Variable-length arrays

```c
void process(int n) {
    int arr[n];
}
```

### Compound literals

```c
struct Point {
    int x, y;
};

struct Point *p = &(struct Point){10, 20};
```

### Designated initializers

```c
struct Point {
    int x;
    int y;
};

struct Point p = {
    .y = 20,
    .x = 10
};
```

### New integer types

```c
#include <stdint.h>

uint8_t a;
uint16_t b;
uint32_t c;
int64_t d;
```

There are many more. These are the ones that stand out to me, and they still appear in modern C code.

## Why I like C

Other languages give you more memory safety and higher-level features. I still come back to C for a few reasons:

- It leaves room for my own decisions. The compiler catches many mistakes, but it doesn't force every design choice on me. Sometimes that freedom is useful. Sometimes it's probably a skill issue on my side.
- Build speed is hard to beat. Even big C projects build faster than any language I've tried. Go comes close, but C is still faster to build, and usually faster to run too.
- The cost of an operation is easier to reason about. I don't know much assembly, but I can still picture how my code turns into assembly underneath, and where the memory accesses, copies, and function calls happen.
- It plays well with other languages. A library written in C can be called from Python, Lua, and many others. Parts of NumPy use C underneath while Python provides the higher-level API.
- The core language is small. Once I know the basics, I can focus on the codebase instead of learning a large runtime.

## Things I don't like about C

There are also parts of C I would happily change:

- Header files. They are useful, but keeping declarations, definitions, and includes organised can become tedious.
- Long comments in library headers bury the declaration or type I need. Projects such as musl take a different approach, but I haven't used musl enough to judge it fairly.
- Error handling gets repetitive. A function returns an error code, and every caller has to check it.
- Undefined behaviour can turn a small mistake into a difficult debugging session. C gives me control, but I have to use that control carefully.

## Future of C

C will probably stay useful for a long time, even as memory-safe languages become more common. Work on the next standard is currently called C2Y, with proposals for features such as `defer` and closures or lambdas. These could make cleanup and callbacks easier to write, but for now they are only proposals.

I like that C keeps changing while keeping its basic character. That is a big reason I keep choosing it.
