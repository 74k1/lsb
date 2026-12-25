/* On AArch64, Linux can map 64 KiB on the first instruction fault.
   Group the short listing path and its constants near the entry point. */
.text : {
  *crt*.o(.text .text.*)
  *libc.a:*(.text.*init* .text.*libc_start* .text.*tls* .text.*thread_area .text.*syscall*
      .text.sccp .text.dummy .text.*errno* .text.*sig* .text.getenv .text.*auxv* .text.*mmap*
      .text.sysconf .text.*str* .text.mem* .text.openat .text.ioctl .text.uname .text.close
      .text.write .text._?xit .text.*lock* .text.*specific .text.*key_create .rodata.values.* .rodata.*_mask)
  *mem*.lo(.text) *set_thread_area.lo(.rodata)
  *(.text.main .text.*__blood_rt* .text.*__blood_drop* .text.__blood_re*
    .text.qfnthunk* .text.*std.rt.*arg* .text.*std.rt.rt_utf8_valid*)
  *(.text.*std.os.* .text.*std.text.*ascii* .text.*std.write* .text.*std.slice_insertion_sort*)
  *(.text.*lsb_lsb.main$* .text.*lsb_lsb.status_of* .text.*lsb_lsb.Options.apply* .text.*lsb_lsb.Output.*)
  *(.text.*lsb_lsb.list_path* .text.*lsb_lsb.read_records* .text.*lsb_lsb.next_entry* .text.*lsb_lsb.show_entries*)
  *(.text.*lsb_lsb.arrange* .text.*lsb_lsb.*rank* .text.*lsb_lsb.print_format* .text.*lsb_lsb.Style.print_entry*)
  *(.rodata..Lswitch.table.*lsb_lsb* .rodata.cst*)
  *(.rodata.str1.1)
}

/* Keep the musl startup state on the first writable page. */
.bss : {
  *(.bss.main_tls .bss.__libc .bss.__environ .bss.__progname* .bss.__hwcap .bss.__stack_chk_guard
    .bss.__sysinfo .bss..L_MergedGlobals .bss.*sig* .bss.unmask* .bss.handler_set .bss.__eintr*)
  *(.bss.__thread_list_lock .bss.__abort_lock .bss.*key* .bss.__pthread_tsd_main)
}
