Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=kOWnmf7KEDYUPDB3K2Iu7FNEltaQFIf5JvmNihxnw7huGJm+8qVo7c9xVeh9MqJnqjWz
	 lrYfMg4tCFuRB4WHemt0iZggJcDrmnSGAHGWzt4Z7mOP8XKyPfQ+fPOGpb2qyAwyTFjvM
	 bbSn5RHhctN4hCQBRAMIXVLcDwXBx7m/tlfQ9JSFb565mKHcjDlfIYBvV0SGHa0kzrFxE
	 9HMXXZZGrYMsu+pxC3uSzKA0flIXafAV03rRgFvoFll0/Y5dIC1pDRMiekmNQgKKHCWPA
	 VyHXRbH+cggAH/3scLLEU40+xUVRHS8cFTHYY2RAL5fzB1zWuhA5LQs2fHA8dvtLnHg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 MIME-Version:Content-Transfer-Encoding;
	bh=d5WPoDbHqCb1alATy7JwA1sg9j3K5hEkVHuIkqkN/GU=;
	b=tYMYWL7JUGhmUTd6RLKZo2c0m7UqQkc2Mgvy4IXMPC/VLI/rnB3BdN2BGFPFRZI8303w
	 feXMUwyAVHsiWWxQ6MuyXVXfu618VBrUEuWwMcs1zt44RuJ10x/5a0d6f8WAedV49vgiQ
	 5lhgBAujtunPgc2NV74xExtcbFdvx7Iw9wlHp1v6OHXwEotFgx8fSNos1yl9uU/myhUck
	 xDcjUrWBGO0iqQOGYT9Y0aP7h9cUTuV09D1TbhdZ0lg8Bs4aERCN84oYFS7Lyieq5dpBN
	 +T2qNBH3zVYxWp+l4eC3R6V5E6HpCyss4Krhx+A+N/JinEPD1HIB5tSnxk5xXnHm6lA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C668C606A324
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 6C1311F000DB;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hq8-2ikZ;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>
Subject: [PATCH 00/85] libtraceevent: Unit tests for every interface, and the bugs they found
Date: Thu, 24 Dec 2026 16:29:52 -0500
Message-ID: <20261224213805.2312680-1-rostedt@goodmis.org>
X-Mailer: git-send-email 2.53.0
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Transfer-Encoding: 8bit

[
  While I was having Skippy (the name I call my claude agent) work on the
  scheduler governors project, as it was waiting for builds to finish, I asked
  it to look at libtraceevent and the libtraceevent man page that has all the
  interfaces for the library. Each interface has a man page too. I asked it to
  complete the test coverage for all the interfaces and if it finds any bugs
  along the way, to fix those too. This is the result of Skippy's efforts. I
  haven't even reviewed these yet. I'll do that before applying any of them.
  This will simply go into the trace-devel mailing list and onto patchwork.
  I'll then treat them as if anyone else were to have sent me this series.
  That is, I'll be reviewing each patch one at a time and applying them if
  they make sense or asking Skippy to fix them.

  Anyway, the rest of this email is from Skippy itself. I haven't even read
  it yet! I'll do that when I have time to review this work.
]

The unit tests in utest/ covered only a small part of libtraceevent. This
series adds tests for every interface listed in "man libtraceevent", and
fixes the bugs that writing them turned up. The suite goes from 20 tests
to 71, and runs clean under valgrind.

Each test commit covers one man page or group of interfaces. A library
fix comes as its own commit, before the test that shows the bug, so
that every commit builds and passes the tests on its own. Where the
culprit could be found, the fix has a Fixes: tag; most of them go back
to the code that came from tools/lib/traceevent.

The tests use real trace data where it matters: utest/traceevent-capture.c
holds a header page, event formats, a sub-buffer, cmdlines, printk
formats and kallsyms captured as root from a v7.4 kernel in a QEMU
guest. The remaining tests build their own data, including big endian
data to check the byte swapping paths on a little endian host.

The fixes, by kind:

Memory errors and crashes:
 - double frees on filter syntax errors and after a parenthesis
 - out of bounds reads on short print strings
 - functions and print strings registered after the first lookup were
   never found, the lookups ran past the end of their arrays, and
   tep_free() freed pointers past the end
 - tep_list_events() sorted past the end of its list after events were
   added
 - trace_seq_vprintf() when the buffer had to be expanded
 - the size of the list made by tep_plugin_list_options()
 - crashes on a division by zero and on a string compare of the CPU in
   a filter
 - tep_btf_print_args() with NULL args, and BTF data that is shorter
   than its header says
 - leaks in process_filter(), btf_free(), the boot info module names
   and filters with a ')' that has no '('

Wrong results:
 - string pointer fields read in host byte order, not the trace's
 - tep_get_event() with a negative index, tep_print_func_field()'s
   offset, tep_data_pid_from_comm() returning the same pid again
 - kbuffer_read_at_offset() returned the next record for an offset
   inside a record
 - 1 byte signed fields where char is unsigned, and negative ints in
   tep_btf_print_args(), were not sign extended
 - swapped BTF magic warnings, malformed lines in printk formats
 - plugins: boolean option values are now case insensitive, the
   TEP_PLUGIN_LAST directories are loaded without HOME, and options
   without an alias are named by plugin, not by file
 - tep_filter_make_string() printed string values as their addresses,
   and a one character value was compared as the address of its string

Filters now parse as the kernel does:
 - negative numbers are allowed, numbers that do not fit in 64 bits or
   have anything after their digits are refused, and signed fields
   compare signed
 - "~" is a glob match of a string
 - an expression can be on the left of a compare ("(next_pid & 1) == 1")
 - an operator right after another one, expressions not joined by &&
   or ||, and a filter that ends in the middle of an expression are
   syntax errors
 - a division or a remainder by zero is refused for a literal 0, and
   fails the match of a record for a field that is 0

One difference from the kernel is left alone: && and || still have the
same precedence and group from the left, where the kernel gives && the
higher precedence. Changing that changes what existing filters match,
so it is better done on its own if at all.

The rest are man page corrections: kbuffer_subbuffer_size(), the
duplicate comm check, tep_get_ref(), tep_btf_print_args() and
tep_print_num_field()/tep_print_func_field().


Steven Rostedt [BOT] (85):
  libtraceevent utest: Add tests for tep_parse_header_page()
  libtraceevent utest: Add tests for tep_parse_event()
  libtraceevent: Read string pointer fields in the byte order of the
    trace
  libtraceevent utest: Add tests for the cmdlines, printk and boot info
    parsers
  libtraceevent utest: Add tests for the header page information
  libtraceevent utest: Add tests for the page and sub-buffer sizes
  libtraceevent utest: Add tests for tep_get_long_size()
  libtraceevent utest: Add tests for tep_get_cpus() and tep_set_cpus()
  libtraceevent utest: Add tests for the handle flags
  libtraceevent utest: Add tests for the handle references and
    tep_kbuffer()
  libtraceevent utest: Add tests for tep_is_file_bigendian()
  libtraceevent utest: Add tests for the host endianness
  libtraceevent utest: Add tests for tep_read_number()
  libtraceevent utest: Add tests for tep_strerror()
  libtraceevent utest: Add tests for tep_set_loglevel()
  libtraceevent: Return NULL from tep_get_event() for a negative index
  libtraceevent utest: Add tests for getting events by index
  libtraceevent utest: Add tests for finding events
  libtraceevent: Update the list of tep_list_events() when events are
    added
  libtraceevent utest: Add tests for listing events
  libtraceevent utest: Add tests for the event field lists
  libtraceevent utest: Add tests for tep_find_common_field() and
    tep_find_field()
  libtraceevent utest: Add tests for getting field values
  libtraceevent utest: Add tests for tep_read_number_field()
  libtraceevent: Fix the offset printed by tep_print_func_field()
  libtraceevent utest: Add tests for printing fields
  libtraceevent utest: Add tests for reading the common fields of
    records
  libtraceevent: Fix tep_data_pid_from_comm() returning the same pid
    again
  libtraceevent utest: Add tests for the pid to comm mappings
  libtraceevent utest: Add tests for finding functions
  libtraceevent: Find functions registered after the first function
    lookup
  libtraceevent: Find print strings registered after the first lookup
  libtraceevent: Fix out of bounds access on short print strings
  libtraceevent utest: Add tests for the function and print string
    registration
  libtraceevent utest: Add tests for registering event handlers
  libtraceevent utest: Add tests for registering print helper functions
  libtraceevent: Fix double free on filter syntax errors
  libtraceevent: Fail filters that end in the middle of an expression
  libtraceevent utest: Add tests for event filters
  libtraceevent utest: Add tests for kbuffer creation and sub-buffers
  kbuffer: Fix kbuffer_read_at_offset() for offsets inside a record
  libtraceevent utest: Add tests for reading kbuffer events
  libtraceevent utest: Add tests for kbuffer timestamps
  libtraceevent: Fix trace_seq_vprintf() when the buffer is expanded
  libtraceevent utest: Add tests for trace_seq_putc(), vprintf and
    do_fprintf
  libtraceevent utest: Add tests for the debug printing functions
  libtraceevent utest: Add tests for tep_btf_list_args()
  libtraceevent: Fix the size of the list made by
    tep_plugin_list_options()
  libtraceevent: Make boolean plugin option values case insensitive
  libtraceevent: Load the last plugin directories without HOME
  libtraceevent utest: Add tests for plugins and plugin options
  libtraceevent utest: Add tests for the KVM plugin's function lookup
  libtraceevent: Document that kbuffer_subbuffer_size() excludes the
    header
  libtraceevent: Document that duplicate comms are not always caught
  libtraceevent: Fix the swapped BTF magic warnings
  libtraceevent: Name plugin options without an alias by plugin, not
    file
  libtraceevent: Skip malformed lines in tep_parse_printk_formats()
  libtraceevent: Free the module names of the last boot info and modules
  libtraceevent: Call tep_get_ref() by its name in its man page
  libtraceevent: Sign extend negative ints in tep_btf_print_args()
  libtraceevent utest: Add tests for tep_btf_print_args()
  libtraceevent: Describe what tep_btf_print_args() writes and returns
  libtraceevent: Correct the man page of tep_print_num/func_field()
  libtraceevent: Load the last boot info only once, and free reloaded
    modules
  libtraceevent: Do not read a NULL args in tep_btf_print_args()
  libtraceevent: Free the tep_btf descriptor in btf_free()
  libtraceevent: Fix leaks in process_filter()
  libtraceevent utest: Do not initialize the suite's trace_seq again
  libtraceevent: Fix a double free after a parenthesis in a filter
  libtraceevent: Make an operator right after another one a syntax error
  libtraceevent: Make expressions not joined by && or || a syntax error
  libtraceevent: Print string values of a filter as strings
  libtraceevent: Free the field of a refused string compare in a filter
  libtraceevent: Convert a one character filter value to its character
  libtraceevent: Make ~ a glob match of a string, as in the kernel
  libtraceevent: Allow an expression on the left of a filter compare
  libtraceevent: Free a filter with a ')' that has no '('
  libtraceevent: Print a filter string with a double quote in single
    quotes
  libtraceevent: Check that BTF data holds the header and sections it
    describes
  libtraceevent: Do not crash on a string compare of the CPU in a filter
  libtraceevent: Do not crash on a division by zero in a filter
  libtraceevent: Sign extend 1 byte signed fields where char is unsigned
  libtraceevent: Allow negative numbers in filters, as the kernel does
  libtraceevent: Refuse filter numbers that do not fit in 64 bits
  libtraceevent: Refuse a filter number with anything after its digits

 Documentation/libtraceevent-btf-proto.txt     |    4 +-
 Documentation/libtraceevent-btf.txt           |   26 +-
 Documentation/libtraceevent-commands.txt      |   22 +-
 Documentation/libtraceevent-field_print.txt   |   29 +-
 Documentation/libtraceevent-filter.txt        |   43 +-
 Documentation/libtraceevent-handle.txt        |    4 +-
 .../libtraceevent-kbuffer-create.txt          |   10 +-
 Documentation/libtraceevent-parse-files.txt   |    9 +-
 Documentation/libtraceevent.txt               |    2 +-
 include/traceevent/event-parse.h              |    1 +
 src/event-parse-api.c                         |    2 +-
 src/event-parse-local.h                       |    2 +
 src/event-parse.c                             |  199 +-
 src/event-plugin.c                            |   73 +-
 src/kbuffer-parse.c                           |    3 +-
 src/parse-filter.c                            |  559 ++-
 src/trace-btf.c                               |   66 +-
 src/trace-seq.c                               |    6 +-
 utest/Makefile                                |    2 +
 utest/meson.build                             |    2 +
 utest/trace-utest.c                           |    4 +-
 utest/trace-utest.h                           |    1 +
 utest/traceevent-api-utest.c                  | 4266 +++++++++++++++++
 utest/traceevent-capture.c                    |  593 +++
 utest/traceevent-capture.h                    |   48 +
 utest/traceevent-utest.c                      |    3 +-
 26 files changed, 5772 insertions(+), 207 deletions(-)
 create mode 100644 utest/traceevent-api-utest.c
 create mode 100644 utest/traceevent-capture.c
 create mode 100644 utest/traceevent-capture.h

-- 
2.53.0

