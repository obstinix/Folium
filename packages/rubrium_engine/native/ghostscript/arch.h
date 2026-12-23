/* What Ghostscript's genarch would print, taken from the compiler instead so
 * that one file serves every 32- and 64-bit little-endian target. */
#ifndef arch_INCLUDED
#define arch_INCLUDED

#if defined(__BYTE_ORDER__) && __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__
#error "Only little-endian targets are supported"
#endif

#define ARCH_ALIGN_SHORT_MOD 2
#define ARCH_ALIGN_INT_MOD 4
#define ARCH_ALIGN_LONG_MOD __SIZEOF_LONG__
#define ARCH_ALIGN_SIZE_T_MOD __SIZEOF_SIZE_T__
#define ARCH_ALIGN_PTR_MOD __SIZEOF_POINTER__
#define ARCH_ALIGN_FLOAT_MOD 4
#define ARCH_ALIGN_DOUBLE_MOD 8
#define ARCH_ALIGN_UINT64_T_MOD 8

#define ARCH_LOG2_SIZEOF_CHAR 0
#define ARCH_LOG2_SIZEOF_SHORT 1
#define ARCH_LOG2_SIZEOF_INT 2
#if __SIZEOF_LONG__ == 8
#define ARCH_LOG2_SIZEOF_LONG 3
#else
#define ARCH_LOG2_SIZEOF_LONG 2
#endif
#define ARCH_LOG2_SIZEOF_LONG_LONG 3
#if __SIZEOF_POINTER__ == 8
#define ARCH_LOG2_SIZEOF_SIZE_T 3
#define ARCH_LOG2_SIZEOF_PTR 3
#else
#define ARCH_LOG2_SIZEOF_SIZE_T 2
#define ARCH_LOG2_SIZEOF_PTR 2
#endif
#define ARCH_LOG2_SIZEOF_FLOAT 2
#define ARCH_LOG2_SIZEOF_DOUBLE 3
#define ARCH_SIZEOF_PTR __SIZEOF_POINTER__
#define ARCH_SIZEOF_SIZE_T __SIZEOF_SIZE_T__
#define ARCH_SIZEOF_FLOAT 4
#define ARCH_SIZEOF_DOUBLE 8
#define ARCH_FLOAT_MANTISSA_BITS 24
#define ARCH_DOUBLE_MANTISSA_BITS 53
#define ARCH_SIZEOF_GX_COLOR_INDEX 8

#define ARCH_MAX_UCHAR ((unsigned char)~(unsigned char)0 + (unsigned char)0)
#define ARCH_MAX_USHORT ((unsigned short)~(unsigned short)0 + (unsigned short)0)
#define ARCH_MAX_UINT ((unsigned int)~0 + (unsigned int)0)
#define ARCH_MAX_ULONG ((unsigned long)~0L + (unsigned long)0)
#define ARCH_MAX_SIZE_T (~(size_t)0)

#define ARCH_IS_BIG_ENDIAN 0
#define ARCH_PTRS_ARE_SIGNED 0
#define ARCH_FLOATS_ARE_IEEE 1
#define ARCH_ARITH_RSHIFT 2
#define ARCH_DIV_NEG_POS_TRUNCATES 1

#endif
