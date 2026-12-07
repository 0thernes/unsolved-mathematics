/*
 * collatz_syracuse_x64.S — Hand-Written x86-64 Assembly Accelerated Syracuse Kernel
 *
 * SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Alexander S. Donahue (ORCID 0009-0006-8168-9648)
 *
 * Signature:
 *   int collatz_syracuse_orbit_x64(
 *       uint64_t x,
 *       uint64_t *out_steps,
 *       uint64_t *out_v2_cocycle,
 *       uint64_t *out_peak);
 *
 * Computes the exact accelerated Syracuse trajectory S(x) = (3x + 1) / 2^{v_2(3x + 1)}
 * for any odd positive uint64_t x until x == 1, returning:
 *   *out_steps      = total Syracuse (odd) steps sigma_S(x)
 *   *out_v2_cocycle = cumulative 2-adic valuation cocycle sum_j v_2(3 S^j(x) + 1)
 *                     (provably equal to shortcut T-steps by Lean theorem
 *                      `thm_collatz_syracuse_k_step_cocycle_law`)
 *   *out_peak       = maximum odd Syracuse value encountered along the orbit
 *
 * Returns 1 on exact completion, 0 if 3x + 1 would overflow uint64_t (checked on
 * every iteration before `lea`), or if x == 0 or even.
 * Supports both Windows x64 (Microsoft ABI) and Linux/macOS System V AMD64 ABI.
 */

#if defined(__x86_64__) || defined(_M_X64)

.intel_syntax noprefix
.text

#if defined(__APPLE__)
.globl _collatz_syracuse_orbit_x64
_collatz_syracuse_orbit_x64:
#else
.globl collatz_syracuse_orbit_x64
#if !defined(_WIN32)
.type collatz_syracuse_orbit_x64, @function
#endif
collatz_syracuse_orbit_x64:
#endif
    push rbx
    push rsi

#if defined(_WIN32)
    /* Microsoft x64 ABI: rcx=x, rdx=out_steps, r8=out_v2, r9=out_peak */
    mov rax, rcx
    mov rbx, rdx
#else
    /* System V AMD64 ABI: rdi=x, rsi=out_steps, rdx=out_v2, rcx=out_peak */
    mov rax, rdi
    mov rbx, rsi
    mov r8, rdx
    mov r9, rcx
#endif

    /* Reject x == 0 or even x */
    test rax, 1
    jz .Lerror

    xor r10, r10                      /* r10 = steps = 0 */
    xor r11, r11                      /* r11 = v2_cocycle = 0 */
    mov rdx, rax                      /* rdx = peak = x */
    movabs rsi, 0x5555555555555554    /* (UINT64_MAX - 1) / 3 = exact overflow guard */

.p2align 4
.Lloop:
    cmp rax, 1
    jbe .Ldone
    cmp rax, rsi
    ja .Lerror

    lea rax, [rax + rax*2 + 1]        /* rax = 3*x + 1 (guaranteed even & nonzero) */
    bsf rcx, rax                      /* rcx = v_2(3*x + 1) >= 1 */
    add r11, rcx                      /* v2_cocycle += v_2 */
    shr rax, cl                       /* rax = (3*x + 1) >> v_2 (odd) */
    inc r10                           /* steps += 1 */
    cmp rax, rdx
    cmova rdx, rax                    /* branchless peak update */
    jmp .Lloop

.Ldone:
    mov [rbx], r10
    mov [r8], r11
    mov [r9], rdx
    mov eax, 1
    pop rsi
    pop rbx
    ret

.Lerror:
    xor eax, eax
    pop rsi
    pop rbx
    ret

#if !defined(_WIN32) && !defined(__APPLE__)
.size collatz_syracuse_orbit_x64, .-collatz_syracuse_orbit_x64
.section .note.GNU-stack,"",@progbits
#endif

#endif
