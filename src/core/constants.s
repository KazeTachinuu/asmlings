# Syscall numbers
.equ SYS_READ,              0
.equ SYS_WRITE,             1
.equ SYS_OPEN,              2
.equ SYS_CLOSE,             3
.equ SYS_FORK,              57
.equ SYS_EXECVE,            59
.equ SYS_EXIT,              60
.equ SYS_WAIT4,             61
.equ SYS_RENAME,            82
.equ SYS_MKDIR,             83
.equ SYS_CHDIR,             80
.equ SYS_UNLINK,            87
.equ SYS_INOTIFY_INIT,      253
.equ SYS_INOTIFY_ADD_WATCH, 254

# File flags
.equ O_WRONLY_CREAT_TRUNC,  0x241   # O_WRONLY | O_CREAT | O_TRUNC
.equ FILE_PERM_RW,          0644    # rw-r--r--
.equ DIR_PERM,              0755    # rwxr-xr-x

# inotify flags: CLOSE_WRITE | MOVED_TO
# Not CREATE: the file is still empty then.
.equ IN_WATCH_MASK,         0x00000088

# Limits
.equ MAX_EXERCISES,         99      # numbers have two digits
.equ MAX_PATH,              256
.equ EXERCISE_SIZE,         264     # MAX_PATH + 8 (state + padding)
.equ INOTIFY_BUF_SIZE,      4096
.equ PROGRESS_WIDTH,        24
.equ RULE_WIDTH,            68
.equ LABEL_WIDTH,           12      # results
.equ HARD_WRAP,             74      # hints are written for this many columns
.equ GDB_NAME_WIDTH,        15      # columns of "info registers"
.equ GDB_HEX_WIDTH,         20
.equ GDB_VALUE_WIDTH,       18
.equ GDB_NOTE_FROM,         75      # narrower, there is no room for a note
.equ GDB_TAUGHT,            0x3036  # "06": the exercise that teaches GDB
.equ ARGUMENTS_SIZE,        0x100000 # above the first %rsp: arguments, names
.equ OVERFLOW_SIZE,         0x400000 # a stack this big means endless calls
.equ STACK_LIMIT,           0x4000000 # further than this from the start is not the stack
.equ STACK_MAX,             8       # values of the stack shown in a result
.equ QUOTED_BINARY,         20      # a binary byte takes the room of 20 letters
.equ CHECK_MS,              300     # a check is visible for at least this long
.equ LOGO_WIDTH,            70      # finish screen
.equ LOGO_END,              76      # the light has left the last line
.equ LIGHT_WIDTH,           4
.equ LIGHT_MS,              11
.equ STEP_MS,               25
.equ LINE_MS,               150
.equ FINISH_ROWS,           16      # room needed to draw in place
.equ DATA_MAX,              4096    # variables copied from an exercise
.equ QUOTED_MAX,            300     # longest text shown in a result
.equ QUOTED_SHORT,          120     # the same, for its input and what it printed
.equ LIST_ROWS_MIN,         16      # list: fill one column before the next
.equ LIST_COLUMN,           22

# Buffer sizes
.equ SOURCE_BUFFER_SIZE,    65536
.equ HINT_BUFFER_SIZE,      4096
.equ EXPECTED_BUF_SIZE,     16384
.equ TEXT_BUF_SIZE,         8192    # one text of a check: input, output, file
.equ OUTPUT_MAX_LEN,        TEXT_BUF_SIZE - 1

# Exercise states
.equ STATE_NOT_DONE,        0
.equ STATE_PASSED,          1
.equ STATE_FAILED,          2
.equ STATE_WRONG_EXIT,      3
.equ STATE_WRONG_OUTPUT,    4
.equ STATE_WRONG_PREDICT,   5
.equ STATE_TIMEOUT,         6
.equ STATE_WRONG_STDERR,    7
.equ STATE_CRASHED,         8
.equ STATE_WRONG_FILE,      9
.equ STATE_NO_EXPECTED,     10
.equ STATE_RUN_ERROR,       11

# run_exercise results that are not exit codes
.equ RUN_ERROR,             -1
.equ RUN_TIMEOUT,           -2
.equ RUN_CRASHED,           -3

# Syscalls for pipes
.equ SYS_IOCTL,             16
.equ SYS_PIPE,              22
.equ SYS_DUP2,              33
.equ SYS_GETPID,            39
.equ SYS_SETRLIMIT,         160
.equ RLIMIT_CORE,           4
.equ SYS_KILL,              62
.equ SYS_PTRACE,            101
.equ SYS_CLOCK_GETTIME,     228
.equ SYS_PIPE2,             293
.equ SYS_FCNTL,             72
.equ F_SETFL,               4
.equ O_NONBLOCK,            0x800
.equ EAGAIN,                11
.equ O_CLOEXEC,             0x80000
.equ CLOCK_MONOTONIC,       1

# Signals
.equ SIGHUP,                1
.equ SIGINT,                2
.equ SIGILL,                4
.equ SIGBUS,                7
.equ SIGFPE,                8
.equ SIGSEGV,               11
.equ SIGTERM,               15
.equ SA_RESTORER,           0x04000000  # required on x86-64
.equ SIGTRAP,               5
.equ SIGKILL,               9
.equ SIGSTOP,               19
.equ SIGTSTP,               20

# Wait flags
.equ WNOHANG,               1
.equ WUNTRACED,             2

# ptrace: used to read the registers of an exercise as it dies
.equ PTRACE_TRACEME,        0
.equ PTRACE_PEEKDATA,       2
.equ PTRACE_CONT,           7
.equ PTRACE_GETREGS,        12
.equ PTRACE_SETOPTIONS,     0x4200
.equ PTRACE_OPTIONS,        0x100041    # EXITKILL | TRACEEXIT | TRACESYSGOOD
.equ PTRACE_SYSCALL,        24
.equ PTRACE_SYSCALL_INFO,   0x420e
.equ SYSCALL_STOP,          0x85        # SIGTRAP | 0x80, from TRACESYSGOOD
.equ SYSCALL_INFO_SIZE,     88
.equ PTRACE_EVENT_EXIT,     6

# Offsets in struct user_regs_struct
.equ REG_RAX,               80
.equ REG_RCX,               88
.equ REG_RBP,               32
.equ REG_R11,               48
.equ REG_RDI,               112
.equ REG_ORIG_RAX,          120
.equ REG_RIP,               128
.equ REG_RSP,               152
.equ USER_REGS_SIZE,        216

# Terminal
.equ TCGETS,                0x5401
.equ TIOCGWINSZ,            0x5413
.equ SIGWINCH_MASK,         1 << 27 # signal 28: the window has a new size
.equ SIGSET_SIZE,           8
.equ SIG_BLOCK,             0
.equ SIG_UNBLOCK,           1
.equ SFD_CLOEXEC,           0x80000
.equ TCSETS,                0x5402
.equ TERM_LFLAG,            12          # offset of c_lflag in struct termios
.equ TERM_RAW_MASK,         ~0xB        # clear ISIG | ICANON | ECHO
.equ KEY_CTRL_C,            3
.equ KEY_CTRL_D,            4
.equ KEY_CTRL_Z,            26

# Default timeout in milliseconds
.equ DEFAULT_TIMEOUT,       2000
.equ DEBOUNCE_MS,           60          # editors emit several events per save

# Poll events
.equ POLLIN,                0x0001
.equ SYS_POLL,              7
.equ SYS_SETPGID,           109
.equ SYS_RT_SIGACTION,      13
.equ SYS_RT_SIGPROCMASK,    14
.equ SYS_SIGNALFD4,         289
