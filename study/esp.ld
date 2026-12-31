ENTRY(_start)
SECTIONS {
  . = 0x3ffb0000;
  .data : { *(.data*) *(.rodata*) }
  .bss : { *(.bss*) *(COMMON) }
  . = 0x40080000;
  .boot : { *(.literal .boot .text) }
  . = 0x40081000;
  .codec : { *(.literal.* .text.*) }
}
