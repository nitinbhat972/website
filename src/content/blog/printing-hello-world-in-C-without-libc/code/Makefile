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
