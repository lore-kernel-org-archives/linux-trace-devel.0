Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=TtXawbUzKych1sm95pzQ63XeGz38NvkT07ZQfGXsspjq9nKjZj9uPp5Wjn+HimYYUYaE
	 kwkPa0U5Nup5pPu5tBvbpQbXt7lnxvg0tmnJRRDrWcWBd1DiQoMcN45C6pyuWgsNpWlq/
	 YJIixdeG4wUejwkMMe2aGBOdCc8FO3yVMYmwzyFWPdM/kIXVcWSsebIZuapR8UiWGaTL6
	 SNr2gkFf4QO+EXgBQB0iJGX3VshORau3N+GzKOx0+H8kgRCSfNLO8XN3RbMCTUTwjGkgc
	 DE+Lsv+gzfFsvcq5Kv59xQpOFLhUOlXyATtoNmH78+u8G9zlP6uFRspWHr53R1RxHAw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=G3P85E8wRyS4IIIrVwJAbDvqZ7SbGCQhXWdHPzf/uFI=;
	b=CqVfcvhkTz2fTaAcTNP6zK6kU1itJb+0TlUMgr0PdkWwtj+U5zfgZMVGSwxeWmCdZZTi
	 E86vnGX0uLU9XK9Nsnec10TZgPmCWwWTVwH/OvVzW+tXe8ZrILzOsF1VMZhcmBglCKGJA
	 8krxD43Ry5GvIjHhzmhRvgO9ybXg8eZFlOfX7fsNNPJHTEJJXb/jo5EfOcwpWklchIkXi
	 zeNAseRJBx5vDTLfl5Hv8xIu33NE0Lm3myzaZR5FFcRkd3coean4wL3r2txEEKE2mcaF3
	 MIU+1C9l2wtKTmDgSw0uJZtPir8p5WPIS78a1UjCU+yccfWWW6wcZakBaiO6piV3LDQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 6EC8B606A324
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 54C431F00AE8;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsQ-2gNC;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 34/85] libtraceevent utest: Add tests for the function and print string registration
Date: Thu, 24 Dec 2026 16:30:26 -0500
Message-ID: <20261224213805.2312680-35-rostedt@goodmis.org>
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

Test tep_get_function_count(), tep_register_function(),
tep_set_function_resolver(), tep_reset_function_resolver() and
tep_register_print_string():

- The function count is the number of text symbols in the captured
  kallsyms, plus the functions registered after; functions registered
  before or after the first lookup are found.

- A resolver replaces the registered functions for the lookups and for
  printing function fields, gets its private data, sets the start
  address, and gives a size of 0; resetting it goes back to the
  registered functions.

- Print strings lose their quotes and a trailing "\n", and are found
  when registered before or after the first lookup.

- 20000 functions registered in rounds, with lookups in between, as a
  kallsyms loaded after some lookups, are all found (in 0.1 second; it
  took 13 seconds when each registration after a lookup sorted all the
  functions again). A symbol of a print format registered since the last
  lookup is found. A handle with functions and print strings registered
  since the last lookup is freed without leaks.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 263 +++++++++++++++++++++++++++++++++++
 1 file changed, 263 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index e4f2a08fc4fb..468e8e6dfd84 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1697,6 +1697,266 @@ static void test_func_find(void)
 	tep_free(tep);
 }
 
+/* Count the text symbols ("T" or "t") in a kallsyms buffer */
+static int count_text_symbols(const char *kallsyms)
+{
+	const char *p;
+	int n = 0;
+
+	for (p = kallsyms; *p; p = strchr(p, '\n') + 1) {
+		const char *type = strchr(p, ' ') + 1;
+
+		if (*type == 'T' || *type == 't')
+			n++;
+	}
+	return n;
+}
+
+#define RESOLVER_START	0xffffffffa0000000ULL
+#define RESOLVER_END	0xffffffffa0001000ULL
+
+struct resolver_data {
+	int		calls;
+};
+
+static char *test_resolver(void *priv, unsigned long long *addrp, char **modp)
+{
+	struct resolver_data *data = priv;
+
+	data->calls++;
+	if (*addrp < RESOLVER_START || *addrp >= RESOLVER_END)
+		return NULL;
+	*addrp = RESOLVER_START;
+	*modp = "resolver_mod";
+	return "resolved_func";
+}
+
+static void test_func_apis(void)
+{
+	struct resolver_data data = { 0 };
+	unsigned long long start;
+	struct tep_handle *tep;
+	struct trace_seq s;
+	unsigned long size;
+	const char *name;
+	int count;
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_get_function_count(tep) == 0);
+	CU_TEST(tep_parse_kallsyms(tep, cap_kallsyms) == 0);
+	count = count_text_symbols(cap_kallsyms);
+	CU_TEST(tep_get_function_count(tep) == count);
+
+	/* Register functions before the first lookup ... */
+	CU_TEST(tep_register_function(tep, "early_func", CAP_TEXT + 0x2000,
+				      "early_mod") == 0);
+	CU_TEST(tep_register_function(tep, "early_end", CAP_TEXT + 0x3000,
+				      NULL) == 0);
+	CU_TEST(tep_get_function_count(tep) == count + 2);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x2010),
+		       "early_func") == 0);
+
+	/* ... and after it */
+	CU_TEST(tep_register_function(tep, "late_func", CAP_TEXT + 0x4000,
+				      NULL) == 0);
+	CU_TEST(tep_register_function(tep, "late_end", CAP_TEXT + 0x5000,
+				      NULL) == 0);
+	CU_TEST(tep_register_function(tep, "late_inside", CAP_TEXT + 0x2800,
+				      NULL) == 0);
+	CU_TEST(tep_get_function_count(tep) == count + 5);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x4010),
+		       "late_func") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x2810),
+		       "late_inside") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x2010),
+		       "early_func") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x85),
+		       "entry_SYSCALL_64") == 0);
+	CU_TEST(tep_find_function_info(tep, CAP_TEXT + 0x2010, &name, &start,
+				       &size) == 1);
+	CU_TEST(size == 0x800);
+
+	/* A resolver replaces the registered functions */
+	CU_TEST(tep_set_function_resolver(tep, test_resolver, &data) == 0);
+	CU_TEST(strcmp(tep_find_function(tep, RESOLVER_START + 0x10),
+		       "resolved_func") == 0);
+	CU_TEST(data.calls == 1);
+	CU_TEST(tep_find_function_address(tep, RESOLVER_START + 0x10) ==
+		RESOLVER_START);
+	CU_TEST(tep_find_function_info(tep, RESOLVER_START + 0x10, &name,
+				       &start, &size) == 1);
+	CU_TEST(strcmp(name, "resolved_func") == 0);
+	CU_TEST(start == RESOLVER_START);
+	CU_TEST(size == 0);
+	CU_TEST(tep_find_function(tep, CAP_TEXT + 0x85) == NULL);
+	CU_TEST(data.calls == 4);
+
+	/* And is used for printing */
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_parse_event(tep, cap_print_format,
+				strlen(cap_print_format), "ftrace") == 0);
+	{
+		struct tep_event *event = tep_find_event(tep, CAP_PRINT_ID);
+		struct tep_record record;
+		unsigned char buf[48];
+
+		/* A print event with an ip in the resolver's range */
+		cap_record(&record, 0);
+		memcpy(buf, record.data, record.size);
+		buf[8] = 0x20; buf[9] = 0; buf[10] = 0; buf[11] = 0xa0;
+		record.data = buf;
+		CU_TEST(tep_print_func_field(&s, "%s", event, "ip", &record,
+					     1) > 0);
+		trace_seq_terminate(&s);
+		CU_TEST(strcmp(s.buffer, "resolved_func/0x20") == 0);
+	}
+
+	/* Resetting it goes back to the registered functions */
+	tep_reset_function_resolver(tep);
+	CU_TEST(tep_find_function(tep, RESOLVER_START + 0x10) == NULL);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x85),
+		       "entry_SYSCALL_64") == 0);
+	tep_free(tep);
+
+	CU_TEST(tep_get_function_count(NULL) == 0);
+	trace_seq_destroy(&s);
+}
+
+#define MANY_BASE	0xffffffffa1000000ULL
+#define MANY_ROUNDS	10
+#define MANY_PER_ROUND	2000
+
+/* The address of function @i of registration round @round */
+static unsigned long long many_addr(unsigned int round, unsigned int i)
+{
+	return MANY_BASE + (i * MANY_ROUNDS + round) * 0x10ULL;
+}
+
+/* An event that prints a field plus the address of a symbol */
+static const char sym_late_format[] =
+	"name: sym_late\n"
+	"ID: 901\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:unsigned long long a;\toffset:8;\tsize:8;\tsigned:0;\n"
+	"\n"
+	"print fmt: \"a=%llx\", REC->a + late_sym\n";
+
+/*
+ * Register many functions, in rounds with lookups in between, as a
+ * kallsyms loaded after some lookups would. Each round sorts its
+ * functions in between those of the earlier rounds.
+ */
+static void test_register_function_many(void)
+{
+	unsigned int round, i;
+	struct tep_handle *tep;
+	const char *func;
+	char name[32];
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_find_function(tep, MANY_BASE) == NULL);
+
+	for (round = 0; round < MANY_ROUNDS; round++) {
+		for (i = 0; i < MANY_PER_ROUND; i++) {
+			snprintf(name, sizeof(name), "f%u_%u", round, i);
+			if (tep_register_function(tep, name, many_addr(round, i),
+						  NULL)) {
+				CU_FAIL("tep_register_function");
+				break;
+			}
+		}
+		/* A function of this round, and one of the first */
+		func = tep_find_function(tep, many_addr(round, 77) + 4);
+		snprintf(name, sizeof(name), "f%u_%u", round, 77);
+		CU_TEST(func != NULL && strcmp(func, name) == 0);
+		func = tep_find_function(tep, many_addr(0, 1998) + 8);
+		CU_TEST(func != NULL && strcmp(func, "f0_1998") == 0);
+	}
+	CU_TEST(tep_get_function_count(tep) == MANY_ROUNDS * MANY_PER_ROUND);
+	CU_TEST(tep_find_function_address(tep, many_addr(3, 500) + 0xf) ==
+		many_addr(3, 500));
+
+	/* A symbol in a print format, registered since the last lookup */
+	CU_TEST(tep_register_function(tep, "late_sym", 0x1000, NULL) == 0);
+	tep_set_long_size(tep, 8);
+	tep_set_file_bigendian(tep, tep_is_bigendian() ? TEP_BIG_ENDIAN :
+			       TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_parse_event(tep, sym_late_format, strlen(sym_late_format),
+				"test") == 0);
+	{
+		unsigned long long a = 0x1000;
+		unsigned short type = 901;
+		unsigned char data[16] = { 0 };
+		struct tep_record record = { .data = data, .size = sizeof(data) };
+		struct trace_seq s;
+
+		memcpy(data, &type, sizeof(type));
+		memcpy(data + 8, &a, sizeof(a));
+		trace_seq_init(&s);
+		tep_print_event(tep, &s, &record, "%s", TEP_PRINT_INFO);
+		trace_seq_terminate(&s);
+		CU_TEST(strcmp(s.buffer, "a=2000") == 0);
+		trace_seq_destroy(&s);
+	}
+
+	/* Freed with functions registered since the last lookup */
+	CU_TEST(tep_register_function(tep, "pending", MANY_BASE - 0x100,
+				      "pending_mod") == 0);
+	tep_free(tep);
+}
+
+static void test_register_print_string(void)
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
+	/* The quotes and a "\n" at the end are stripped */
+	CU_TEST(tep_register_print_string(tep, "\"quoted\\n\"", 0x1000) == 0);
+	CU_TEST(tep_register_print_string(tep, "\"newline\\n inside\"",
+					  0x2000) == 0);
+	CU_TEST(tep_register_print_string(tep, "plain", 0x3000) == 0);
+	CU_TEST(tep_register_print_string(tep, "\"x\"", 0x4000) == 0);
+	CU_TEST(tep_register_print_string(tep, "\"\"", 0x5000) == 0);
+	CU_TEST(tep_register_print_string(tep, "", 0x5800) == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x1000, false), "quoted") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x2000, false),
+		       "newline\\n inside") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x3000, false), "plain") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x4000, false), "x") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x5000, false), "") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x5800, false), "") == 0);
+
+	/* Strings registered after the first lookup are found too */
+	CU_TEST(tep_register_print_string(tep, "\"late\"", 0x1800) == 0);
+	CU_TEST(tep_register_print_string(tep, "\"later\"", 0x6000) == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x1800, false), "late") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x6000, false), "later") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x1000, false), "quoted") == 0);
+	CU_TEST(strcmp(print_ptr_str(tep, &s, 0x7000, false), "7000") == 0);
+
+	/* Freed with strings registered since the last lookup */
+	CU_TEST(tep_register_print_string(tep, "\"pending\"", 0x8000) == 0);
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1739,4 +1999,7 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "parse record common fields", test_record_parse);
 	CU_add_test(suite, "pid to comm mappings", test_commands);
 	CU_add_test(suite, "find functions", test_func_find);
+	CU_add_test(suite, "function APIs", test_func_apis);
+	CU_add_test(suite, "register many functions", test_register_function_many);
+	CU_add_test(suite, "register print strings", test_register_print_string);
 }
-- 
2.53.0

