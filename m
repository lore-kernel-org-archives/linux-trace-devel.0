Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=QlTdEIBvDlynA3n+3trtvV5TqL1vO1CsKp5xVJpDBIw6qeWK97LrTkuAvst1fR+reVm2
	 zStdK2azvLqlwnDE8uIwE3mUiD8iMBeRvZjlpW1ndn0i+FeZtePIe53GwnlkDuSfxu6BG
	 P8RiA/cMiCRrqhD106bDorX81b4xG0FA2ek09OnIbB4igxemvj8lT5gtpU2CW4YOqceet
	 osA+978AXsBvR8aZ+RL5gELjipki+pDYeRW7p0w1xkZWB3IkKxu/ZszFG5BP9Q3L1Rbrg
	 x7HpDBIb+lTyChmwrftCQNDfi1L259smYfbsT9SVHZdaZX8jlNkZ7YCz/HpZXzxVAWw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=IjYjho4ZkKuuy/LvsvOVFUUfYkigkApLcs9F3LmAqGg=;
	b=JSqryZAk/eRE2+AoN38fenjRUEm7GFGGWBjcJWUfdMte9giw1zq4wN23mtQqCiS1GN5T
	 JsZ5oa6DeFuhSpdQjhp6KNXyj+RYjbILtYErRrbIX6kFrazFkB3pExqvyRFd+Yqpc0i83
	 tImtfCR8SN6E+TCXd8TIqOUCmu7bv9qvLCI3y5PiPfZqiDSCopcRIY7NS5MsetZEKLpsF
	 akXhrq4kCsCTwV9neD1Oz/MuYExHqpPb/jLD1ApvCwtVW2oCMtceCZoorSCMEjv3lcoU1
	 1mEpLRay4cu8Dl9rK3EiL6NfXkaI4jSJUGtfTmdAh4UIViZv+DVDiNNy5mDA8qBv1nQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7416E606A686
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 638321F008B0;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsb-2tK9;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 36/85] libtraceevent utest: Add tests for registering print helper functions
Date: Thu, 24 Dec 2026 16:30:28 -0500
Message-ID: <20261224213805.2312680-37-rostedt@goodmis.org>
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

Test tep_register_print_function() and tep_unregister_print_function():
helpers registered with int, long and string arguments are called with
the values of the record's fields when an event whose print format
uses them is printed (their return value printed for "%d", their own
output for "%s"), an invalid argument type is rejected with
TEP_ERRNO__INVALID_ARG_TYPE, unregistering needs the same function and
name, and an event using an unregistered helper fails to parse its
print format.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 125 +++++++++++++++++++++++++++++++++++
 1 file changed, 125 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 48e715a78e91..a0aa6b665faf 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -5,6 +5,7 @@
  * traceevent-capture.c).
  */
 #include <errno.h>
+#include <stdint.h>
 #include <stdio.h>
 #include <stdlib.h>
 #include <string.h>
@@ -2069,6 +2070,129 @@ static void test_event_handler(void)
 	trace_seq_destroy(&s);
 }
 
+static const char helper_format[] =
+	"name: helper\n"
+	"ID: 970\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:int val;\toffset:8;\tsize:4;\tsigned:1;\n"
+	"\tfield:char comm[8];\toffset:12;\tsize:8;\tsigned:0;\n"
+	"\n"
+	"print fmt: \"double=%d len=%d name=%s\", "
+	"test_double(REC->val), test_len(REC->comm), test_name(REC->val)\n";
+
+/* A little endian helper event: val = 21, comm = "abcde" */
+static const unsigned char helper_data[] = {
+	0xca, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
+	21, 0, 0, 0,
+	'a', 'b', 'c', 'd', 'e', 0, 0, 0,
+};
+
+static unsigned long long test_double(struct trace_seq *s,
+				      unsigned long long *args)
+{
+	return args[0] * 2;
+}
+
+static unsigned long long test_len(struct trace_seq *s,
+				   unsigned long long *args)
+{
+	return strlen((char *)(uintptr_t)args[0]);
+}
+
+static unsigned long long test_name(struct trace_seq *s,
+				    unsigned long long *args)
+{
+	return trace_seq_printf(s, "<%llu>", args[0]);
+}
+
+static const char *print_helper(struct tep_handle *tep, struct trace_seq *s)
+{
+	struct tep_record record;
+
+	memset(&record, 0, sizeof(record));
+	record.data = (void *)helper_data;
+	record.size = sizeof(helper_data);
+	trace_seq_reset(s);
+	tep_print_event(tep, s, &record, "%s", TEP_PRINT_INFO);
+	trace_seq_terminate(s);
+	return s->buffer;
+}
+
+static void test_print_function(void)
+{
+	struct tep_handle *tep;
+	struct tep_event *event;
+	struct trace_seq s;
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+
+	CU_TEST(tep_register_print_function(tep, test_double,
+					    TEP_FUNC_ARG_INT, "test_double",
+					    TEP_FUNC_ARG_INT,
+					    TEP_FUNC_ARG_VOID) == 0);
+	CU_TEST(tep_register_print_function(tep, test_len, TEP_FUNC_ARG_INT,
+					    "test_len", TEP_FUNC_ARG_STRING,
+					    TEP_FUNC_ARG_VOID) == 0);
+	CU_TEST(tep_register_print_function(tep, test_name,
+					    TEP_FUNC_ARG_STRING, "test_name",
+					    TEP_FUNC_ARG_LONG,
+					    TEP_FUNC_ARG_VOID) == 0);
+	/* An invalid argument type */
+	CU_TEST(tep_register_print_function(tep, test_double,
+					    TEP_FUNC_ARG_INT, "test_bad",
+					    TEP_FUNC_ARG_INT,
+					    TEP_FUNC_ARG_MAX_TYPES,
+					    TEP_FUNC_ARG_VOID) ==
+		TEP_ERRNO__INVALID_ARG_TYPE);
+
+	/* The helpers are called when printing the event */
+	CU_TEST(tep_parse_event(tep, helper_format, strlen(helper_format),
+				"test") == 0);
+	event = tep_find_event(tep, 970);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(!(event->flags & TEP_EVENT_FL_FAILED));
+	CU_TEST(strcmp(print_helper(tep, &s), "double=42 len=5 name=<21>") == 0);
+
+	/* Unregistering needs the same function and name */
+	CU_TEST(tep_unregister_print_function(tep, test_len,
+					      "test_double") == -1);
+	CU_TEST(tep_unregister_print_function(tep, test_double,
+					      "test_nothing") == -1);
+	CU_TEST(tep_unregister_print_function(tep, test_double,
+					      "test_double") == 0);
+	CU_TEST(tep_unregister_print_function(tep, test_double,
+					      "test_double") == -1);
+	CU_TEST(tep_unregister_print_function(tep, test_len, "test_len") == 0);
+	CU_TEST(tep_unregister_print_function(tep, test_name, "test_name") == 0);
+	tep_free(tep);
+
+	/* Without the helpers, the print format can not be parsed */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_register_print_function(tep, test_double,
+					    TEP_FUNC_ARG_INT, "test_double",
+					    TEP_FUNC_ARG_INT,
+					    TEP_FUNC_ARG_VOID) == 0);
+	CU_TEST(tep_unregister_print_function(tep, test_double,
+					      "test_double") == 0);
+	CU_TEST(tep_parse_event(tep, helper_format, strlen(helper_format),
+				"test") == 0);
+	event = tep_find_event(tep, 970);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(event->flags & TEP_EVENT_FL_FAILED);
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2115,4 +2239,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "register many functions", test_register_function_many);
 	CU_add_test(suite, "register print strings", test_register_print_string);
 	CU_add_test(suite, "event handlers", test_event_handler);
+	CU_add_test(suite, "print helper functions", test_print_function);
 }
-- 
2.53.0

