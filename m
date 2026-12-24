Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=RWKYt5sxk2ooy+SuddgLXz7TPLZi5N79hIJmx/Xv84UqUYH/cciDMW4W1+BvR4ESulDX
	 VZaI4ZHFwDoXgoD8lhoGPawAvhbsf7BSyrm+wvs1mJoHM0SJHY0trgo8e3gPF05f2AMph
	 6DhnlJfY3TmxHSEeoKFMCrZu3LorkC1Fj4msdNROV0Pdl89/qLszLPamhAjVF4zFLc6+A
	 /Os36m3EzA35ILroXbj0iE7VGnkOoRLAUJqBp8gIdqY9QDRCH4ABNVp21pRxwVuSvi49J
	 MfZTo7KQnEE+togRZgEK2YivMdtPshBVyL4CoUu3PsJscgi6Jqgdd8Ht8k8ScKPuMhg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=Nw4wjHpOHzhZCdQEioa/bGcQ8/NNi5tKoMgMJeN5zBM=;
	b=ZIiKLz4sXUPoQq1JanzGPeX21FKjbtZbYdifMRfZP8lYttG3vJarmW9xZ0ztbdNHGpce
	 knuKsNmjBQUMyZovlsav1rkT02M6FZNxm9BAs8uPBVIVcBSt8UJX9jiphXO+hUZwYlCYi
	 GlWj2O0uRO1S0RnAvHXUdiKt4fFtPIuaLZFUb6twJUd2M73bMp50B/o5CpXaCJAMt1AwS
	 W8i2Cs9TzjNEdqsNUNy7GUXBmwjiSAy09wekUQBMIDqePiwoxwaKcKxCY5P1jc0mjAKP4
	 2OZgNx/O5ExWCwkAgZZ5ZfsMSBq/NeljKcievtjbbnPhtmBezkmOovPIz4m3G06E1Tg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id A54BB606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 93B861F00AEA;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009htN-41DV;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 46/85] libtraceevent utest: Add tests for the debug printing functions
Date: Thu, 24 Dec 2026 16:30:38 -0500
Message-ID: <20261224213805.2312680-47-rostedt@goodmis.org>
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

Test tep_print_funcs(), tep_print_printk(), tep_set_test_filters() and
tep_plugin_print_options(), capturing what they write to stdout:

- tep_print_funcs() prints every function of the captured kallsyms
  (and a registered module function with its module), sorted by
  address, and tep_print_printk() every captured printk format; the
  expected lines are made from the captured text by the test.

- With test filters set, adding a filter prints it; without, or after
  they are cleared, nothing is printed.

- tep_plugin_print_options() writes the fields of registered options,
  and no longer writes them once they are removed.

Make the stderr capture helper work for stdout as well.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 156 +++++++++++++++++++++++++++++++++--
 1 file changed, 150 insertions(+), 6 deletions(-)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index b0973e932293..f466cd1319da 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -831,8 +831,10 @@ static void test_strerror(void)
 }
 
 /* Run @func with stderr going to a file, and return what it printed */
-static char *capture_stderr(void (*func)(void *), void *data)
+/* Return what @func wrote to @stream (stdout or stderr) */
+static char *capture_output(FILE *stream, void (*func)(void *), void *data)
 {
+	int stream_fd = fileno(stream);
 	char *buf = NULL;
 	size_t size = 0;
 	FILE *fp;
@@ -842,12 +844,12 @@ static char *capture_stderr(void (*func)(void *), void *data)
 	fp = tmpfile();
 	if (!fp)
 		return NULL;
-	fflush(stderr);
-	save = dup(STDERR_FILENO);
-	dup2(fileno(fp), STDERR_FILENO);
+	fflush(stream);
+	save = dup(stream_fd);
+	dup2(fileno(fp), stream_fd);
 	func(data);
-	fflush(stderr);
-	dup2(save, STDERR_FILENO);
+	fflush(stream);
+	dup2(save, stream_fd);
 	close(save);
 
 	fd = fileno(fp);
@@ -861,6 +863,11 @@ static char *capture_stderr(void (*func)(void *), void *data)
 	return buf;
 }
 
+static char *capture_stderr(void (*func)(void *), void *data)
+{
+	return capture_output(stderr, func, data);
+}
+
 /* Fails with the warning "Failed to parse kallsyms" */
 static void bad_kallsyms(void *data)
 {
@@ -2753,6 +2760,142 @@ static void test_trace_seq(void)
 	trace_seq_destroy(&s);
 }
 
+static void call_print_funcs(void *data)
+{
+	tep_print_funcs(data);
+}
+
+static void call_print_printk(void *data)
+{
+	tep_print_printk(data);
+}
+
+static void add_test_filter(void *data)
+{
+	struct tep_event_filter *filter = data;
+
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 62") == 0);
+}
+
+/* The number of lines in @out, or -1 if they are not sorted by address */
+static int count_sorted_lines(const char *out)
+{
+	unsigned long long addr, last = 0;
+	const char *p;
+	int n = 0;
+
+	for (p = out; *p; p = strchr(p, '\n') + 1, n++) {
+		if (!strchr(p, '\n') || sscanf(p, "%llx", &addr) != 1 ||
+		    addr < last)
+			return -1;
+		last = addr;
+	}
+	return n;
+}
+
+static void test_debug_print(void)
+{
+	static struct tep_plugin_option options[] = {
+		{ .file = "plugin_test.so", .name = "opt1",
+		  .plugin_alias = "test", .description = "first option",
+		  .value = "1", .set = 1 },
+		{ .file = "plugin_test.so", .name = "opt2",
+		  .description = "second option" },
+		{ .name = NULL },
+	};
+	const char expect_options[] =
+		"    file:\tplugin_test.so\n"
+		"  plugin:\ttest\n"
+		"  option:\topt1\n"
+		"    desc:\tfirst option\n"
+		"   value:\t1\n"
+		"     set:\t1\n"
+		"------------\n"
+		"    file:\tplugin_test.so\n"
+		"  option:\topt2\n"
+		"    desc:\tsecond option\n"
+		"     set:\t0\n";
+	struct tep_event_filter *filter;
+	unsigned long long addr;
+	struct tep_handle *tep;
+	char line[256], name[128];
+	struct trace_seq s;
+	const char *p;
+	char *out;
+	int n;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_parse_kallsyms(tep, cap_kallsyms) == 0);
+	CU_TEST(tep_parse_printk_formats(tep, cap_printk_formats) == 0);
+	CU_TEST(tep_register_function(tep, "mod_func", 0xffffffffc0001000ULL,
+				      "test_mod") == 0);
+
+	/* Every captured (text) symbol, sorted, and the module function */
+	out = capture_output(stdout, call_print_funcs, tep);
+	CU_TEST_FATAL(out != NULL);
+	for (n = 0, p = cap_kallsyms; *p; p = strchr(p, '\n') + 1, n++) {
+		CU_TEST_FATAL(sscanf(p, "%llx %*c %127s", &addr, name) == 2);
+		snprintf(line, sizeof(line), "%016llx %s\n", addr, name);
+		CU_TEST(strstr(out, line) != NULL);
+	}
+	CU_TEST(n == 49);
+	CU_TEST(strstr(out, "ffffffffc0001000 mod_func [test_mod]\n") != NULL);
+	CU_TEST(count_sorted_lines(out) == n + 1);
+	free(out);
+
+	/* Every captured printk format, sorted */
+	out = capture_output(stdout, call_print_printk, tep);
+	CU_TEST_FATAL(out != NULL);
+	for (n = 0, p = cap_printk_formats; *p; p = strchr(p, '\n') + 1, n++) {
+		CU_TEST_FATAL(sscanf(p, "0x%llx : \"%127[^\"]\"", &addr,
+				     name) == 2);
+		snprintf(line, sizeof(line), "%016llx %s\n", addr, name);
+		CU_TEST(strstr(out, line) != NULL);
+	}
+	CU_TEST(n == 59);
+	CU_TEST(count_sorted_lines(out) == n);
+	free(out);
+	tep_free(tep);
+
+	/* Test filters print the filter when it is added */
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	out = capture_output(stdout, add_test_filter, filter);
+	CU_TEST(out != NULL && strlen(out) == 0);
+	free(out);
+	tep_set_test_filters(tep, 1);
+	out = capture_output(stdout, add_test_filter, filter);
+	CU_TEST(out != NULL && strncmp(out, " 'sched_switch: ", 16) == 0 &&
+		strstr(out, "next_pid") && strstr(out, "62"));
+	free(out);
+	tep_set_test_filters(tep, 0);
+	out = capture_output(stdout, add_test_filter, filter);
+	CU_TEST(out != NULL && strlen(out) == 0);
+	free(out);
+	tep_filter_free(filter);
+	tep_free(tep);
+	/* Can take NULL */
+	tep_set_test_filters(NULL, 1);
+
+	/* The registered plugin options, the last registered first */
+	trace_seq_init(&s);
+	CU_TEST(tep_plugin_add_options("plugin_test.so", options) == 0);
+	tep_plugin_print_options(&s);
+	trace_seq_terminate(&s);
+	CU_TEST(strncmp(s.buffer, expect_options,
+			strlen(expect_options)) == 0);
+	tep_plugin_remove_options(options);
+	trace_seq_reset(&s);
+	tep_plugin_print_options(&s);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "plugin_test.so") == NULL);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2805,4 +2948,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "kbuffer read", test_kbuffer_read);
 	CU_add_test(suite, "kbuffer timestamps", test_kbuffer_timestamp);
 	CU_add_test(suite, "trace_seq", test_trace_seq);
+	CU_add_test(suite, "debug printing", test_debug_print);
 }
-- 
2.53.0

