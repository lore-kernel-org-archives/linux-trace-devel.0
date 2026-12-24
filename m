Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=rDTZMTUFXgV1YnJ7++qVBXDJST7w8qHHrbN1jWS0zy2pG4JPgJd3/hfI4flymYaWaEbO
	 7nzVOgvC8qrTCt3UFgk9EKZdIQDJewQAGYSOI0qJFKi9M9NJadOLXDF1I8TfcmJ7x+o4Q
	 rEV6XBFHiPNQZkRyNcfhGu3rrU8TkIv+lgJdB93bH85JhMCZwKdZYk5oCPUD+I0R2YFrN
	 6FcHDuTDvv4xlXUdEtRw5vqolOZxfDkq17mUcKqdzJ+KfoAly4eDs8UmIiFQGkC5KKd1I
	 MJROcuOq5rNq+DI2TFngqWyeryEPugIiCG83LQFVDERyxQMqq5ctvZfbIne1SpSMmEA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=ab5Dm/s3DNY883D6bDzQcqf4K4KIqG2SjhOY7NZqrpU=;
	b=KUminnj3gTYqop5w33FJDIeUSwA9jG5kuy+VCeLvUzQH6+vE4ne8WtTJIWkufmnA7thd
	 wc2Ozs3K4e6SaZjaXn9mcDAI1gMN8jSEeUtNmVlE0TdF54m++3U1OnZr8KTtGuF6+JsXc
	 cge7XFxdOoFeqCQ2vX+uMEP6/wJdhOFrhhcIXb1/UN2up8LjCFnzRzTdHrEAV7rwLhd8m
	 wwWGnp9Q8V6NlYhmzaxvQGKVEcsmt8iv86S6Duwk+o8UurVnAhAsW4qoADJy6CqkE4f8/
	 nB8tpup+ZKTjqhftx32gjLiMoMAOBqf/KbGrZgQW7jDmNlFxK12Bd2Fze9z1/4XLwjw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id AED31606A320
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 744791F000E4;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqN-3EC5;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 04/85] libtraceevent utest: Add tests for the cmdlines, printk and boot info parsers
Date: Thu, 24 Dec 2026 16:29:56 -0500
Message-ID: <20261224213805.2312680-5-rostedt@goodmis.org>
X-Mailer: git-send-email 2.53.0
In-Reply-To: <20261224213805.2312680-1-rostedt@goodmis.org>
References: <20261224213805.2312680-1-rostedt@goodmis.org>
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

From: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>

Test tep_parse_saved_cmdlines(), tep_parse_printk_formats(),
tep_parse_last_boot_info() and tep_load_modules():

- The pids of the captured saved_cmdlines map to their comms, and so do
  the pids and comms recorded in the captured sched_switch events;
  unknown pids give "<...>", and malformed lines fail.

- Strings of the captured printk_formats are printed, without their
  quotes, for "%s" of a pointer field holding their address, also when
  the trace data is big endian; unknown addresses are printed in hex.

- With the captured kallsyms, "# Current" changes nothing, and the
  last_boot_info of a previous boot maps its kernel addresses to the
  current functions; with /proc/modules loaded (before or after), its
  module addresses map to the module's current functions. Bad input
  fails, and the modules string does not need to be nul terminated.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 246 +++++++++++++++++++++++++++++++++++
 1 file changed, 246 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 2c01f2dc8c5c..03ae3b8a986c 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -47,6 +47,18 @@ static void cap_record(struct tep_record *record, int i)
 	record->data = (void *)(cap_subbuf + cap_events[i].offset + 4);
 }
 
+/* Read little endian numbers from the captured raw data */
+static unsigned int cap_le32(const unsigned char *p)
+{
+	return p[0] | p[1] << 8 | p[2] << 16 | (unsigned int)p[3] << 24;
+}
+
+/* The data of the captured event @i */
+static const unsigned char *cap_data(int i)
+{
+	return cap_subbuf + cap_events[i].offset + 4;
+}
+
 /* Print @fmt of the captured event @i into @s, and terminate it */
 static const char *cap_print(struct tep_handle *tep, struct trace_seq *s,
 			     int i, const char *fmt)
@@ -208,6 +220,236 @@ static void test_parse_event_errors(void)
 	tep_free(tep);
 }
 
+/* The content of the captured saved_cmdlines */
+static const struct {
+	int		pid;
+	const char	*comm;
+} cap_cmdlines[] = {
+	{  1, "init" }, { 62, "init" }, { 12, "kworker/0:1" },
+	{ 16, "rcu_preempt" }, { 63, "init" }, { 28, "pr/ttyS0" },
+	{ 64, "init" },
+};
+
+#define ARRAY_SIZE(a) (sizeof(a) / sizeof((a)[0]))
+
+static void test_parse_saved_cmdlines(void)
+{
+	struct tep_handle *tep;
+	unsigned int i;
+	int n = 0;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	CU_TEST(tep_parse_saved_cmdlines(tep, cap_saved_cmdlines) == 0);
+	for (i = 0; i < ARRAY_SIZE(cap_cmdlines); i++)
+		CU_TEST(strcmp(tep_data_comm_from_pid(tep, cap_cmdlines[i].pid),
+			       cap_cmdlines[i].comm) == 0);
+
+	/*
+	 * The comms recorded in the sched_switch events must match the
+	 * ones loaded for their pids (pid 0 is not in saved_cmdlines).
+	 */
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		const unsigned char *data = cap_data(i);
+		int prev_pid, next_pid;
+
+		if (cap_events[i].type != CAP_SCHED_SWITCH_ID)
+			continue;
+		/* prev_comm at 8, prev_pid at 24, next_comm at 40, next_pid at 56 */
+		prev_pid = cap_le32(data + 24);
+		next_pid = cap_le32(data + 56);
+		if (prev_pid) {
+			CU_TEST(strcmp(tep_data_comm_from_pid(tep, prev_pid),
+				       (const char *)data + 8) == 0);
+			n++;
+		}
+		if (next_pid) {
+			CU_TEST(strcmp(tep_data_comm_from_pid(tep, next_pid),
+				       (const char *)data + 40) == 0);
+			n++;
+		}
+	}
+	CU_TEST(n > 0);
+
+	/* A pid that is not in the file */
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 4242), "<...>") == 0);
+	tep_free(tep);
+
+	/* Malformed lines */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_parse_saved_cmdlines(tep, "12\n") == -1);
+	CU_TEST(tep_parse_saved_cmdlines(tep, "init 12\n") == -1);
+	tep_free(tep);
+}
+
+#define PTR_STR_ID	950
+static const char ptr_str_format[] =
+	"name: ptr_str\n"
+	"ID: 950\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:const char * str;\toffset:8;\tsize:8;\tsigned:0;\n"
+	"\n"
+	"print fmt: \"%s\", REC->str\n";
+
+/* Print a ptr_str event with @addr, in the byte order @big_endian */
+static const char *print_ptr_str(struct tep_handle *tep, struct trace_seq *s,
+				 unsigned long long addr, bool big_endian)
+{
+	static unsigned char data[16];
+	struct tep_record record;
+	int i;
+
+	memset(data, 0, sizeof(data));
+	for (i = 0; i < 8; i++)
+		data[big_endian ? 15 - i : 8 + i] = addr >> (i * 8);
+	data[big_endian ? 1 : 0] = PTR_STR_ID & 0xff;
+	data[big_endian ? 0 : 1] = PTR_STR_ID >> 8;
+
+	memset(&record, 0, sizeof(record));
+	record.data = data;
+	record.size = sizeof(data);
+	trace_seq_reset(s);
+	tep_print_event(tep, s, &record, "%s", TEP_PRINT_INFO);
+	trace_seq_terminate(s);
+	return s->buffer;
+}
+
+static void test_parse_printk_formats(void)
+{
+	struct tep_handle *tep;
+	struct trace_seq s;
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_parse_event(tep, ptr_str_format, strlen(ptr_str_format),
+				"test") == 0);
+
+	CU_TEST(tep_parse_printk_formats(tep, cap_printk_formats) == 0);
+
+	/* Entries of the captured printk_formats, the quotes stripped */
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0xffffffffba2c36cfULL, false),
+		       "rcu_preempt") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0xffffffffba2c36dbULL, false),
+		       "End context switch") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0xffffffffba2c386eULL, false),
+		       "NQ") == 0);
+	/* An address that is not in the file is printed as is */
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0xffffffffba2c36d0ULL, false),
+		       "ffffffffba2c36d0") == 0);
+
+	/* The address is read in the byte order of the trace data */
+	tep_set_file_bigendian(tep, TEP_BIG_ENDIAN);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0xffffffffba2c36cfULL, true),
+		       "rcu_preempt") == 0);
+
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
+/* The start of the kernel text in the captured kallsyms */
+#define CAP_TEXT		0xffffffffb8600000ULL
+/* Where the kernel and a module were in a "previous boot" */
+#define OLD_TEXT		0xffffffff81000000ULL
+#define OLD_MOD			0xffffffffc0100000ULL
+#define CUR_MOD			0xffffffffc0200000ULL
+
+static void test_parse_last_boot_info(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_parse_kallsyms(tep, cap_kallsyms) == 0);
+
+	/* entry_SYSCALL_64 is at _text + 0x80 in the captured kallsyms */
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x85),
+		       "entry_SYSCALL_64") == 0);
+
+	/* The current boot: nothing changes */
+	CU_TEST(tep_parse_last_boot_info(tep, "# Current\n") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x85),
+		       "entry_SYSCALL_64") == 0);
+
+	CU_TEST(tep_parse_last_boot_info(tep, NULL) == -1);
+	CU_TEST(tep_parse_last_boot_info(tep, "bad\n") == -1);
+
+	/* Addresses of the previous boot map to the current functions */
+	CU_TEST(tep_parse_last_boot_info(tep, "ffffffff81000000\t[kernel]\n") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, OLD_TEXT + 0x85),
+		       "entry_SYSCALL_64") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, OLD_TEXT + 0x1030),
+		       "asm_exc_divide_error") == 0);
+	tep_free(tep);
+}
+
+static const char last_boot_mods[] =
+	"ffffffff81000000\t[kernel]\n"
+	"ffffffffc0100000\tmymod\n";
+
+static char proc_modules[] =
+	"othermod 8192 0 - Live 0xffffffffc0300000\n"
+	"mymod 16384 0 - Live 0xffffffffc0200000\n";
+
+static struct tep_handle *boot_mods_tep(bool modules_first)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	if (!tep)
+		return NULL;
+	CU_TEST(tep_parse_kallsyms(tep, cap_kallsyms) == 0);
+	CU_TEST(tep_register_function(tep, "mod_func", CUR_MOD + 0x1000,
+				      "mymod") == 0);
+	CU_TEST(tep_register_function(tep, "mod_func_end", CUR_MOD + 0x2000,
+				      "mymod") == 0);
+
+	if (modules_first)
+		CU_TEST(tep_load_modules(tep, proc_modules,
+					 strlen(proc_modules)) == 0);
+	CU_TEST(tep_parse_last_boot_info(tep, last_boot_mods) == 0);
+	if (!modules_first)
+		CU_TEST(tep_load_modules(tep, proc_modules,
+					 strlen(proc_modules)) == 0);
+	return tep;
+}
+
+static void test_load_modules(void)
+{
+	struct tep_handle *tep;
+	int i;
+
+	for (i = 0; i < 2; i++) {
+		tep = boot_mods_tep(i);
+		CU_TEST_FATAL(tep != NULL);
+		/* Module addresses of the previous boot map to the current module */
+		CU_TEST(strcmp(tep_find_function(tep, OLD_MOD + 0x1010),
+			       "mod_func") == 0);
+		/* And kernel addresses still map to the kernel */
+		CU_TEST(strcmp(tep_find_function(tep, OLD_TEXT + 0x85),
+			       "entry_SYSCALL_64") == 0);
+		tep_free(tep);
+	}
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_load_modules(tep, NULL, 0) == -1);
+	CU_TEST(tep_load_modules(tep, (char *)"mymod 16384\n", 12) == -1);
+	/* The string does not need to be nul terminated */
+	CU_TEST(tep_load_modules(tep, proc_modules,
+				 strchr(proc_modules, '\n') - proc_modules) == 0);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -223,4 +465,8 @@ void test_traceevent_api(void)
 		    test_parse_header_page_old);
 	CU_add_test(suite, "parse event formats", test_parse_event);
 	CU_add_test(suite, "parse bad event formats", test_parse_event_errors);
+	CU_add_test(suite, "parse saved_cmdlines", test_parse_saved_cmdlines);
+	CU_add_test(suite, "parse printk_formats", test_parse_printk_formats);
+	CU_add_test(suite, "parse last_boot_info", test_parse_last_boot_info);
+	CU_add_test(suite, "load modules", test_load_modules);
 }
-- 
2.53.0

