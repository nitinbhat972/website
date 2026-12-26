typedef long ssize_t;
typedef unsigned long size_t;

#define FD_STDIN 0
#define FD_STDOUT 1
#define FD_STDERR 2

// We need mark this extern to tell compiler
// the symbol is defined in some other file
// and linker will find that symbol
extern void exit(int return_code);
extern ssize_t write(int fd, const void *buf, size_t count);

size_t strlen(const char *s) {
  size_t len = 0;

  // Because C strings are null terminated
  while (s[len] != '\0')
    len++;

  return len;
}

// the standard library version retuns the number of character written not
// the number of bytes written. But we are going for this
// for simplicity
ssize_t print(const char *s) {
  size_t slen = strlen(s);
  size_t bytes_written = write(FD_STDOUT, s, slen);

  // We are returning -1 for error and number of bytes on successfull
  return bytes_written < 0 ? -1 : bytes_written;
}

int main(void) {
  print("Hello world\n");

  return 0;
}

void _start(void) {
  // exit syscall from syscall.asm
  // Passing argument here will fill the value in rdi register
  // which can be used from our syscall.asm
  exit(main());
}
