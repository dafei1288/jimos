/* Linker script for JimLang OS kernel */

ENTRY(_start)

SECTIONS
{
    /* Kernel starts at 1MB (higher half kernel) */
    . = 1M;

    /* Multiboot header must be early */
    .multiboot : ALIGN(4K)
    {
        *(.multiboot)
    }

    /* Read-only code and data */
    .text : ALIGN(4K)
    {
        *(.text)
        *(.text.*)
    }

    .rodata : ALIGN(4K)
    {
        *(.rodata)
        *(.rodata.*)
    }

    /* Read-write data (initialized) */
    .data : ALIGN(4K)
    {
        *(.data)
        *(.data.*)
    }

    /* Read-write data (uninitialized) and stack */
    .bss : ALIGN(4K)
    {
        *(COMMON)
        *(.bss)
        *(.bss.*)
    }

    /* Discard unnecessary sections */
    /DISCARD/ :
    {
        *(.comment)
        *(.note.*)
        *(.eh_frame)
    }
}
