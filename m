Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=QsQuKDcspK89kTOcMs8Dsrf8Oz8tOi9koNw1hM0vqW42UwnK16YZ0rGsyNJLtp45sT7H
	 etcrD/fdULqlusjpOz1UIRTXw9RKfsj1vDw5HdgGn0qq2UmSi7jV1UzsFwOdoEkVPqhrE
	 gibZfKD6Q4+JxAiC7mB3MT3wdcmxduD7GnYGWa2FsdWA4W3guHx1Ycz7b7dLbz/9ONXab
	 ViGV7BZNOurXy6NfodZvK8thMxrXQifPDn01OVV0O5AZQgvXEmQvXArHH01BnvhMA05vL
	 JPtHmx18L1lsnV8pCliaUmjDTSluCP7bNGPg3DtfTCVcnvUyF7Rx1Dhr+K4tiOn55pg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=4v6ej7eH0+IxkXytegn5GBu+/YPEMJ4h6iJIEO14pAs=;
	b=JuiY+RhglzMMcYAvOrPe1I+paCEHYXsP83DaON67D/TsezXom6m1WhYxmcPrtlz8CCxN
	 HAHY24wFANvVyiw7eDkbf2DSK4vX2vh6A4Vs+h2wemXIVekDGrC7HjOQ9xfNlDpTc1319
	 nGlkmkee6Cn4d4XTQWZC0fvseuJ4xs8FPz4t/1uOnVPvfA2kYrevFBqRBNJOWQoJpfCqn
	 6TJeAcyrllb92nZjJDmIdiKoPjHBlILQkr7lqKyKP5O92gVpHr5YAUOsfk/NfbPGhjW52
	 2uvYyDyTphfX/dp4EnCbHYTdPFNQ9ToTA0nTRw4l/xuUqHVfnU3WKC19KMhwgULj6pA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 66D9E606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 5722D1F00AEB;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsX-2mj9;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 35/85] libtraceevent utest: Add tests for registering event handlers
Date: Thu, 24 Dec 2026 16:30:27 -0500
Message-ID: <20261224213805.2312680-36-rostedt@goodmis.org>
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

Test tep_register_event_handler() and tep_unregister_event_handler()
with the captured formats and records:

- A handler registered by ID, or by system and name, for a parsed event
  returns TEP_REGISTER_SUCCESS_OVERWRITE and prints the record instead
  of its print format, with its context; when it returns non zero, the
  print format output follows. Other events and the raw output are not
  affected.

- Unregistering needs the same function and context, and brings back
  the print format output; a name that does not match the ID does not
  select the event.

- Handlers registered before their event is parsed return
  TEP_REGISTER_SUCCESS, are used once it is parsed, and can be
  unregistered before or after that.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 113 +++++++++++++++++++++++++++++++++++
 1 file changed, 113 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 468e8e6dfd84..48e715a78e91 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1957,6 +1957,118 @@ static void test_register_print_string(void)
 	trace_seq_destroy(&s);
 }
 
+/* Print the pid of a sched_wakeup or next_pid of a sched_switch */
+static int pid_handler(struct trace_seq *s, struct tep_record *record,
+		       struct tep_event *event, void *context)
+{
+	unsigned long long val;
+	const char *name;
+
+	name = strcmp(event->name, "sched_switch") == 0 ? "next_pid" : "pid";
+	if (tep_get_field_val(s, event, name, record, &val, 1))
+		return -1;
+	trace_seq_printf(s, "%s:%llu", (char *)context, val);
+	return 0;
+}
+
+/* The same, but asks for the default output to follow */
+static int pid_handler_pretty(struct trace_seq *s, struct tep_record *record,
+			      struct tep_event *event, void *context)
+{
+	pid_handler(s, record, event, context);
+	trace_seq_puts(s, " | ");
+	return 1;
+}
+
+static void test_event_handler(void)
+{
+	char ctx1[] = "ctx1", ctx2[] = "ctx2";
+	struct tep_handle *tep;
+	struct trace_seq s;
+
+	trace_seq_init(&s);
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* By ID, on an event that is already parsed */
+	CU_TEST(tep_register_event_handler(tep, CAP_SCHED_WAKEUP_ID, NULL, NULL,
+					   pid_handler, ctx1) ==
+		TEP_REGISTER_SUCCESS_OVERWRITE);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"), "ctx1:62") == 0);
+	/* Other events are not affected */
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+
+	/* By system and name, replacing the handler and context */
+	CU_TEST(tep_register_event_handler(tep, -1, "sched", "sched_wakeup",
+					   pid_handler_pretty, ctx2) ==
+		TEP_REGISTER_SUCCESS_OVERWRITE);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"),
+		       "ctx2:62 | " CAP_EV3_WAKEUP_INFO) == 0);
+
+	/* The raw output does not use the handler */
+	{
+		struct tep_record record;
+
+		cap_record(&record, 3);
+		trace_seq_reset(&s);
+		tep_print_event(tep, &s, &record, "%s", TEP_PRINT_INFO_RAW);
+		trace_seq_terminate(&s);
+		CU_TEST(strstr(s.buffer, "ctx2") == NULL);
+	}
+
+	/* Unregistering needs the same function and context */
+	CU_TEST(tep_unregister_event_handler(tep, -1, "sched", "sched_wakeup",
+					     pid_handler_pretty, ctx1) == -1);
+	CU_TEST(tep_unregister_event_handler(tep, -1, "sched", "sched_wakeup",
+					     pid_handler, ctx2) == -1);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"),
+		       "ctx2:62 | " CAP_EV3_WAKEUP_INFO) == 0);
+	CU_TEST(tep_unregister_event_handler(tep, CAP_SCHED_WAKEUP_ID, NULL,
+					     NULL, pid_handler_pretty,
+					     ctx2) == 0);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"), CAP_EV3_WAKEUP_INFO) == 0);
+	CU_TEST(tep_unregister_event_handler(tep, CAP_SCHED_WAKEUP_ID, NULL,
+					     NULL, pid_handler_pretty,
+					     ctx2) == -1);
+
+	/* A name that does not match the ID */
+	CU_TEST(tep_register_event_handler(tep, CAP_SCHED_WAKEUP_ID, "sched",
+					   "sched_switch", pid_handler,
+					   ctx1) == TEP_REGISTER_SUCCESS);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"), CAP_EV3_WAKEUP_INFO) == 0);
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+	CU_TEST(tep_unregister_event_handler(tep, CAP_SCHED_WAKEUP_ID, "sched",
+					     "sched_switch", pid_handler,
+					     ctx1) == 0);
+	tep_free(tep);
+
+	/* Handlers for events that are parsed later */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+	CU_TEST(tep_register_event_handler(tep, -1, "sched", "sched_switch",
+					   pid_handler, ctx1) ==
+		TEP_REGISTER_SUCCESS);
+	CU_TEST(tep_register_event_handler(tep, CAP_SCHED_WAKEUP_ID, NULL, NULL,
+					   pid_handler, ctx2) ==
+		TEP_REGISTER_SUCCESS);
+	/* Removed before the event is parsed */
+	CU_TEST(tep_unregister_event_handler(tep, CAP_SCHED_WAKEUP_ID, NULL,
+					     NULL, pid_handler, ctx2) == 0);
+	CU_TEST(tep_parse_event(tep, cap_sched_switch_format,
+				strlen(cap_sched_switch_format), "sched") == 0);
+	CU_TEST(tep_parse_event(tep, cap_sched_wakeup_format,
+				strlen(cap_sched_wakeup_format), "sched") == 0);
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), "ctx1:62") == 0);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"), CAP_EV3_WAKEUP_INFO) == 0);
+	CU_TEST(tep_unregister_event_handler(tep, -1, "sched", "sched_switch",
+					     pid_handler, ctx1) == 0);
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2002,4 +2114,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "function APIs", test_func_apis);
 	CU_add_test(suite, "register many functions", test_register_function_many);
 	CU_add_test(suite, "register print strings", test_register_print_string);
+	CU_add_test(suite, "event handlers", test_event_handler);
 }
-- 
2.53.0

