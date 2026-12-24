Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=VzCEJVVrK+DlYdxuobSQqQqixyIOzdd6jQeMqUA9z6aFI1Mf0m65Kv49wTRwNh3vFs2/
	 sYY9aLQ37GArxyZRtNMHxxak2RTZeK3IYnLOeW/pw75pNZgSisKz7ZH2Yo0E9ocjIrZaw
	 ks6MQ1nlyc2ob+WfGwDToh3FuCK8ZWPlZf0WF+LMYLKBX+KOQIIJwYrDIEO/L3Y8Z1AD1
	 C3DOTHp9UsqZOZp4UhrYnkGZPszn9lnj/J7p6Pwh7dwOQU25BFZBjnAYlaKvIcOlim7Qq
	 U0b3h+LOKkPa1BhfOUP+qyCzeODAYUMYS0S1S5wCGsNCBn7jTS0Rrh8f0qDuc+MjOnA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=BlBNBvXYqBVmOzoUPwsHfv6JtRAdFmupnvDhskj+Nvg=;
	b=OjhaeTEhFWIh98KjIl4JlVBQWg422VI/mg6QVYG3S7N1e8OjesB6daRuhIml7QslzDmR
	 1CDBW4FRA6Jf2aa+Fk3EEApZnA5QRiJ6xtoe9xm2z6JH8s5Jb+FS024m0HLU8HugfFgmp
	 8W0gt14A9xVdr9ykroHOnQmLEgnKm4n66ZMRNmAlufU+LwEcRg80Yjv3UehF+g2la9CCw
	 XhU4Qax428Gv8asms4Kpig1b63pVnRZeqCMlnMen246zOZaDCSH+fWm149RoIowCkMAq+
	 foEr0tDSPwR3O1lDGIcb9YYfRMIFhtv474x6piSVpPl5h4r/qthO9J44Yrbg0yqRBwg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 292FB606A33C
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 0F6E91F00AE7;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrb-1P1Q;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 23/85] libtraceevent utest: Add tests for getting field values
Date: Thu, 24 Dec 2026 16:30:15 -0500
Message-ID: <20261224213805.2312680-24-rostedt@goodmis.org>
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

Test tep_get_field_val(), tep_get_common_field_val(),
tep_get_any_field_val() and tep_get_field_raw() with a captured
sched_switch record: they return the values found in its raw data, the
event and common field functions only find their kind of fields, array
fields are not numbers, a NULL event fails, and errors are written to
the trace_seq only when asked to. tep_get_field_raw() points into the
record (the comms, and the text of a captured trace_marker write), and
for __data_loc and __rel_loc fields at the data they locate, giving
its length.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 131 +++++++++++++++++++++++++++++++++++
 1 file changed, 131 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index f4e6c32f761e..89c559b9516a 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1221,6 +1221,136 @@ static void test_field_find(void)
 	tep_free(tep);
 }
 
+#define DYN_ID		960
+static const char dyn_format[] =
+	"name: dyn\n"
+	"ID: 960\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:__data_loc char[] name;\toffset:8;\tsize:4;\tsigned:0;\n"
+	"\tfield:__rel_loc char[] rel;\toffset:12;\tsize:4;\tsigned:0;\n"
+	"\n"
+	"print fmt: \"name=%s rel=%s\", __get_str(name), __get_rel_str(rel)\n";
+
+/*
+ * A little endian dyn event: name is "hello" at 16 (6 bytes with the
+ * nul), rel is "world!" at 22, which is 6 bytes after the end of the
+ * rel field (12 + 4).
+ */
+static const unsigned char dyn_data[] = {
+	0xc0, 0x03, 0x00, 0x00, 0x2a, 0x00, 0x00, 0x00,
+	16, 0, 6, 0,
+	6, 0, 7, 0,
+	'h', 'e', 'l', 'l', 'o', 0,
+	'w', 'o', 'r', 'l', 'd', '!', 0,
+	0, 0, 0,
+};
+
+static void test_field_get_val(void)
+{
+	struct tep_event *event, *dyn;
+	unsigned long long val;
+	struct tep_record record;
+	struct tep_handle *tep;
+	struct trace_seq s;
+	char *raw;
+	int len;
+
+	trace_seq_init(&s);
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	event = tep_find_event(tep, CAP_SCHED_SWITCH_ID);
+	CU_TEST_FATAL(event != NULL);
+
+	/* Captured event 1: init (1) switching to init (62) */
+	cap_record(&record, 1);
+	CU_TEST(tep_get_field_val(&s, event, "next_pid", &record, &val, 1) == 0);
+	CU_TEST(val == 62);
+	CU_TEST(tep_get_field_val(&s, event, "prev_state", &record, &val, 1) == 0);
+	CU_TEST(val == 1);
+	CU_TEST(tep_get_any_field_val(&s, event, "next_prio", &record, &val, 1) == 0);
+	CU_TEST(val == 120);
+	CU_TEST(tep_get_common_field_val(&s, event, "common_pid", &record,
+					 &val, 1) == 0);
+	CU_TEST(val == (unsigned long long)cap_events[1].pid);
+	CU_TEST(tep_get_any_field_val(&s, event, "common_preempt_count",
+				      &record, &val, 1) == 0);
+	CU_TEST(val == (unsigned long long)cap_events[1].preempt_count);
+	CU_TEST(tep_get_common_field_val(&s, event, "common_type", &record,
+					 &val, 1) == 0);
+	CU_TEST(val == CAP_SCHED_SWITCH_ID);
+	/* Nothing was printed on success */
+	CU_TEST(s.len == 0);
+
+	/* Errors: wrong kind of field, unknown field, not a number */
+	CU_TEST(tep_get_field_val(&s, event, "common_pid", &record, &val, 0) == -1);
+	CU_TEST(tep_get_common_field_val(&s, event, "next_pid", &record,
+					 &val, 0) == -1);
+	CU_TEST(tep_get_any_field_val(&s, event, "nothing", &record, &val, 0) == -1);
+	CU_TEST(tep_get_field_val(&s, event, "prev_comm", &record, &val, 0) == -1);
+	CU_TEST(tep_get_field_val(&s, NULL, "next_pid", &record, &val, 0) == -1);
+	/* With err set, the errors are written to s */
+	CU_TEST(s.len == 0);
+	CU_TEST(tep_get_field_val(&s, event, "nothing", &record, &val, 1) == -1);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "nothing") != NULL);
+	trace_seq_reset(&s);
+	CU_TEST(tep_get_any_field_val(&s, event, "prev_comm", &record, &val, 1) == -1);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "prev_comm") != NULL);
+	trace_seq_reset(&s);
+
+	/* Raw data of fields */
+	raw = tep_get_field_raw(&s, event, "next_comm", &record, &len, 1);
+	CU_TEST(raw == (char *)cap_data(1) + 40);
+	CU_TEST(len == 16);
+	CU_TEST(raw && strcmp(raw, "init") == 0);
+	raw = tep_get_field_raw(&s, event, "prev_comm", &record, NULL, 1);
+	CU_TEST(raw == (char *)cap_data(1) + 8);
+	CU_TEST(s.len == 0);
+	CU_TEST(tep_get_field_raw(&s, event, "common_pid", &record, &len, 0) == NULL);
+	CU_TEST(tep_get_field_raw(&s, NULL, "next_comm", &record, &len, 0) == NULL);
+	CU_TEST(s.len == 0);
+	CU_TEST(tep_get_field_raw(&s, event, "nothing", &record, &len, 1) == NULL);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "nothing") != NULL);
+	trace_seq_reset(&s);
+
+	/* The text of the captured trace_marker write */
+	event = tep_find_event(tep, CAP_PRINT_ID);
+	CU_TEST_FATAL(event != NULL);
+	cap_record(&record, 0);
+	raw = tep_get_field_raw(&s, event, "buf", &record, &len, 1);
+	CU_TEST(raw == (char *)cap_data(0) + 16);
+	CU_TEST(raw && strcmp(raw, CAP_MARKER "\n") == 0);
+
+	/* Dynamic fields: the location and size are in the field */
+	CU_TEST(tep_parse_event(tep, dyn_format, strlen(dyn_format), "test") == 0);
+	dyn = tep_find_event(tep, DYN_ID);
+	CU_TEST_FATAL(dyn != NULL);
+	memset(&record, 0, sizeof(record));
+	record.data = (void *)dyn_data;
+	record.size = sizeof(dyn_data);
+	raw = tep_get_field_raw(&s, dyn, "name", &record, &len, 1);
+	CU_TEST(raw == (char *)dyn_data + 16);
+	CU_TEST(len == 6);
+	CU_TEST(raw && strcmp(raw, "hello") == 0);
+	raw = tep_get_field_raw(&s, dyn, "rel", &record, &len, 1);
+	CU_TEST(raw == (char *)dyn_data + 22);
+	CU_TEST(len == 7);
+	CU_TEST(raw && strcmp(raw, "world!") == 0);
+	CU_TEST(tep_get_common_field_val(&s, dyn, "common_pid", &record,
+					 &val, 1) == 0);
+	CU_TEST(val == 42);
+
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1257,4 +1387,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "list events", test_event_list);
 	CU_add_test(suite, "event field lists", test_event_fields);
 	CU_add_test(suite, "find event fields", test_field_find);
+	CU_add_test(suite, "get field values", test_field_get_val);
 }
-- 
2.53.0

