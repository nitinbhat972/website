section .text ;; .text section contains our source code
  global exit ;; Marking exit as global symbol so that we can call this symbol from our C code.
  global write ;; Marking write as global too

exit:
  ;; Moving value 60 in rax register
  mov rax, 60 ;; Here 60 is our syscall number

  ;; Similarly moving value 0 in rdi register
  ;; Call this from C with argument will fill
  ;; this value with its first argument
  ; mov rdi, 0 ;; Here 0 means exit with exit code 0 which is equvalent to exit(0)

  syscall ;; Finally calling our syscall
  ;; No ret needed after exit: the kernel terminates the process,
  ;; so execution never returns here and falls into write below.

write:
  ;; write(int fd, const void *buf, size_t count)
  mov rax, 1 ;; Here 1 is the syscall number for write

  ;; These register will be updated by call write from C
  ; mov rdi, 1 ;; Here one is for stdout
  ; mov rsi, buf ;; Here msg if the buf
  ; mov rdx, count ;; Here count is the length of the text you want to print
  syscall

  ;; We need ret here because we want to return to C 
  ;; after calling the syscall without this you will 
  ;; get segfault because there is no instruction after write
  ret
