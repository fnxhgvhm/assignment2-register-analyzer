# Assignment 2: Register Analyzer

Omarova Zhanel, IT-2605

## A. Project overview

This project is an x86-64 assembly program written in NASM using SASM. It demonstrates four topics: registers, addressing modes, processor flags, and bitwise operations. The results are checked using the debugger.

## B. Registers

Registers are small and fast storage locations inside the CPU. They temporarily store data and addresses. RAX is a 64-bit register. EAX is its lower 32 bits, AX is its lower 16 bits, AL is its lower 8 bits, and AH contains bits 8–15.

| Instruction | RAX after it |
|---|---|
| `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` |
| `mov al, 0x55` | `0x123456789ABCDE55` |
| `mov ax, 0x1122` | `0x123456789ABC1122` |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |

The table shows how writing to different parts of RAX changes its value. Writing to AL changes only the lowest 8 bits. Writing to AX changes the lowest 16 bits, while the other bits stay the same. Writing to EAX changes the lowest 32 bits and automatically clears the upper 32 bits to zero. This is a special rule in x86-64.

### Special registers

RIP stores the address of the next instruction. It increases as the CPU executes instructions. For example, it changed from `0x4014fc` to `0x40150c` between the first and second breakpoints.

RFLAGS stores information about the results of operations. Its value was `0x202` before the subtraction and changed to `0x246` after `25 - 25`. The ZF flag became 1 because the result was zero.

RSP points to the top of the stack. Its value stayed the same during our experiment.

RBP is used as the base pointer for a stack frame.

CS is the code segment register. SS is the stack segment register. DS is the data segment register, and ES is an extra segment register. We only checked these registers and did not change their values.

RAX, RBX, RCX, and RDX are general-purpose registers. RIP, RFLAGS, and the segment registers have special purposes. RSP and RBP are also general-purpose registers, but they are commonly used for stack operations.

![Values loaded from memory](docs/screenshots/reg-1.png)
*Values loaded from memory*

![BYTE and WORD loaded into AL and DX](docs/screenshots/reg-2.png)
*BYTE and WORD loaded into AL and DX*

![RAX before the experiment](docs/screenshots/reg-3.png)
*RAX before the experiment*

![After writing AL](docs/screenshots/reg-4.png)
*After writing AL*

![After writing AX](docs/screenshots/reg-5.png)
*After writing AX*

![After writing EAX](docs/screenshots/reg-6.png)
*After writing EAX*

![RBX, RCX, RDX experiments](docs/screenshots/reg-7.png)
*RBX, RCX, RDX experiments*

## C. Addressing modes


| Mode | Example | Result |
|---|---|---|
| Register | `mov rax, rbx` | copy of RBX |
| Immediate | `mov rcx, 100` | 100 |
| Direct | `mov rax, [numbers]` | 10 |
| Register-indirect | `mov rax, [rbx]` | 10 |
| Based-indexed | `mov rax, [rbx + rcx*8]` | 30 |
| Displacement | `mov rax, [rbx + 8]` | 20 |
| Displacement + indexed | `mov rax, [rbx + rcx*8 + 16]` | 50 |

There are different ways to get data in assembly language.

In register addressing, the value is copied from another register. For example, `mov rax, rbx` copies the value of RBX into RAX.

In immediate addressing, the value is written directly in the instruction. For example, `mov rcx, 100` puts 100 into RCX.

In direct addressing, the instruction uses a memory label to find the value. In our example, the label `numbers` points to the first value in memory.

In register-indirect addressing, a register stores the memory address. The CPU uses this address to read the value.

In based-indexed addressing, the address is calculated using a base register and an index register. The index is multiplied by the scale value. In our example, the scale is 8 because each `dq` value uses 8 bytes.

In displacement addressing, a constant number is added to the base address. For example, `[rbx + 8]` reads the next value after the first one.

Displacement and indexed addressing use both an index and a constant offset. This allows the program to access different positions in an array.

### Effective address

An effective address is the memory address calculated by the CPU before reading data. It uses a base address, an index, a scale, and a displacement.

The formula is:

`Base + Index * Scale + Displacement`

For example, RBX = `0x40302b` and RCX = 2. The scale is 8 and the displacement is 16.

`0x40302b + 2 * 8 + 16 = 0x40304b`

This address points to `numbers[4]`, which contains the value 50.

![Register and immediate addressing](docs/screenshots/addr-1.png)
*Register and immediate addressing*

![Direct and register-indirect addressing](docs/screenshots/addr-2.png)
*Direct and register-indirect addressing*

![Based-indexed addressing](docs/screenshots/addr-3.png)
*Based-indexed addressing*

![Displacement addressing and memory variables](docs/screenshots/addr-4.png)
*Displacement addressing and memory variables*

## D. Processor flags

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | `0` | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | `0x80` | 0 | 0 | 1 | 1 |

Processor flags show information about the result of an operation.

ZF (Zero Flag) becomes 1 when the result is zero. In the first example, 25 - 25 gives zero, so ZF is 1.

CF (Carry Flag) shows a carry or a borrow in unsigned arithmetic. In the second example, 3 - 5 needs a borrow, so CF is 1.

SF (Sign Flag) shows the sign of the result. It becomes 1 when the highest bit is 1. This means the result is negative when interpreted as a signed number.

OF (Overflow Flag) shows an overflow in signed arithmetic. In the third example, 127 + 1 gives `0x80`, which represents -128 in signed 8-bit numbers. Therefore, OF is 1.

CF and OF are different. CF is used for unsigned numbers, while OF is used for signed numbers. They show different types of overflow.

![ZF after 25 - 25](docs/screenshots/flags-1.png)
*ZF after 25 - 25*

![CF and SF after 3 - 5](docs/screenshots/flags-2.png)
*CF and SF after 3 - 5*

![OF and SF after 127 + 1](docs/screenshots/flags-3.png)
*OF and SF after 127 + 1*

## E. Bitwise operations

Values: A = `0x3C` = `00111100`, B = `0x0F` = `00001111`

| Operation | Hex | Binary |
|---|---|---|
| A AND B | `0x0C` | `00001100` |
| A OR B | `0x3F` | `00111111` |
| A XOR B | `0x33` | `00110011` |
| NOT A | `0xC3` | `11000011` |

Bitwise operations work with individual bits of numbers.

AND gives 1 only when both bits are 1. It can be used to keep selected bits and clear other bits.

OR gives 1 when at least one bit is 1. It can be used to turn specific bits on.

XOR gives 1 when the two bits are different. It can be used to switch selected bits.

NOT changes every bit to its opposite. A 1 becomes 0, and a 0 becomes 1. The NOT instruction does not change the processor flags.

These operations are useful for working with binary data, checking values, and changing specific bits.

![AND result](docs/screenshots/bit-1.png)
*AND result*

![OR result](docs/screenshots/bit-2.png)
*OR result*

![XOR result](docs/screenshots/bit-3.png)
*XOR result*

![NOT result and memory variables](docs/screenshots/bit-4.png)
*NOT result and memory variables*

## F. How to compile and run

Source file: `src/register_analyzer.asm`

1. Open SASM and select the x86-64 mode.
2. Open the source file `src/register_analyzer.asm`.
3. Click Build and Run to compile and start the program.
4. To check the results, set breakpoints on the lines with `nop` instructions and press F5. Open the registers and memory panels to see the values.

## G. Reflection

During this assignment, I learned how registers store data and how different register sizes work. I also learned how the CPU finds values in memory using different addressing modes. I understood how processor flags show the results of arithmetic operations and how bitwise operations change individual bits.

The most difficult part was understanding how memory addresses are calculated, especially when using an index and displacement together. Checking the values in the debugger helped me understand how the instructions work. This assignment also helped me become more familiar with NASM and SASM.

## AI use

Tool: Claude (Anthropic).
Used for: explaining assembly concepts, giving guidance on writing the code, helping with Git commands, and checking the README text.