ENTRY(gz_encode)
SECTIONS {
  . = 0x10000;
  .text : { *(.text .text.*) }
  .rodata : { *(.rodata .rodata.*) }
  /DISCARD/ : { *(.eh_frame .eh_frame.* .comment .note.*) }
}
