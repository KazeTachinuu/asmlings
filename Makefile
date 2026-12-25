.PHONY: all clean test check-deps docs

SRCS = asmlings.s $(wildcard src/*.s src/*/*.s)

all: asmlings

asmlings: $(SRCS)
	as --64 -o asmlings.o asmlings.s
	ld -o asmlings asmlings.o
	@rm -f asmlings.o

clean:
	rm -f asmlings asmlings.o .asmlings_tmp_*

test: asmlings check-deps
	@bats tests/test.bats

docs:
	python3 docs/asm-101/figures.py
	typst compile --input lang=en docs/asm-101/course.typ docs/ASM-101-EN.pdf
	typst compile --input lang=fr docs/asm-101/course.typ docs/ASM-101-FR.pdf

check-deps:
	@command -v bats >/dev/null || \
		{ echo "Error: bats not found. Install the bats package."; exit 1; }
	@command -v timeout >/dev/null || \
		{ echo "Error: timeout not found. Install coreutils."; exit 1; }
