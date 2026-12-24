Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=e95g90344msdzWuTAnCsMzaTmsUtaa61M18ydXtrBtLWAsAiOh+Sx4su64wHi/4tAJ29
	 ium5HR6p9mT+Uc8buOsYMaKHMOIsrv6fJHq6/KhpYF4NonYgotmpqxSlHQECdYKdoGR6m
	 SbEAqw5NV87nwpOU22ynFGYr2j4l99A+4zDfO9DHdgGXNTO0vrN9erRKNkc7j9Nq6dsM3
	 +VuO0agH9p4zBjW7aDz+0V1BZqgwVhWghAT3UwK2WkxAaLynlWV0bwjM7kM5zhtjZG/zM
	 e8mJjz+rZCJN8vNc1mtL689KIeZzTTW3Z0HHU9FwftKmcKL1fqkBZaciVdgxL58rI6w==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=HorZcUFphKpA2FE8HYE+cHkFoxgVXLwm4jd1m3S0r80=;
	b=D1rWsL1j2kdMQ08mnwgsxuZOiM9kGqklzF86ovp34T/7Zg+yr7SFIh7ZBkmRqm2T5xVh
	 NhM7AKl1nbmb8073baUpfk+5cYOb1UNSPUB3X6qKPZ4oJPPKbBRiGVWCH1x07QMdMsevq
	 wxkYRQq9VHq54SpFRTjbZJZMXmtPx+BGxQzJNAjplFk9TsOdy5t4TkQ0wCiVvL1vfPbFS
	 djoULoNW9qFDDwmWYVnmmAfc83/q7Ga8AC4uas3D+eqg1lB57S+C8s5tGc+6NltML5DOn
	 EtMd8P3i/PFxyGUS479n4QGFfQxaz6T3yRDNXgPldMih+ab7NEoBSuJZba0C6YHzQYg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 46013606A697
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 2FA051F008B5;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hro-1m8z;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 26/85] libtraceevent utest: Add tests for printing fields
Date: Thu, 24 Dec 2026 16:30:18 -0500
Message-ID: <20261224213805.2312680-27-rostedt@goodmis.org>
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

Test tep_print_fields(), tep_record_print_fields() and
tep_record_print_selected_fields() with captured sched_switch and
sched_wakeup records: each field is printed as " name=value" with the
values of the raw data, using the event's print format where a field
appears in it ("%03d" for target_cpu), and the select mask picks the
fields by their index.

Test tep_print_num_field() and tep_print_func_field(): the value is
printed with the given format and a positive number is returned, the
function field gives the function and the offset of the address in it
(or the address when no function is known), and missing or non numeric
fields return -1, printing an error only when asked to.

The ip of the captured trace_marker write is used for the function
field, with functions registered around it (kallsyms was not captured
that far).

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 100 +++++++++++++++++++++++++++++++++++
 1 file changed, 100 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 2cbd5f615be6..b27c39adc70e 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1404,6 +1404,105 @@ static void test_read_number_field(void)
 	tep_free(tep);
 }
 
+/* Functions around the ip of the captured trace_marker writes (not captured) */
+#define MARKER_IP		0xffffffffb8a70041ULL
+#define MARKER_FUNC		0xffffffffb8a70000ULL
+#define MARKER_FUNC_END		0xffffffffb8a70100ULL
+
+static void test_field_print(void)
+{
+	struct tep_event *switch_event, *wakeup_event, *print_event;
+	struct tep_record record;
+	struct tep_handle *tep;
+	struct trace_seq s;
+
+	trace_seq_init(&s);
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	switch_event = tep_find_event(tep, CAP_SCHED_SWITCH_ID);
+	wakeup_event = tep_find_event(tep, CAP_SCHED_WAKEUP_ID);
+	print_event = tep_find_event(tep, CAP_PRINT_ID);
+	CU_TEST_FATAL(switch_event && wakeup_event && print_event);
+
+	/* Every field, by name, from the captured sched_switch record */
+	cap_record(&record, 1);
+	tep_record_print_fields(&s, &record, switch_event);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, " prev_comm=init prev_pid=1 prev_prio=120"
+		       " prev_state=1 next_comm=init next_pid=62"
+		       " next_prio=120") == 0);
+	trace_seq_reset(&s);
+	tep_print_fields(&s, record.data, record.size, switch_event);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, " prev_comm=init prev_pid=1 prev_prio=120"
+		       " prev_state=1 next_comm=init next_pid=62"
+		       " next_prio=120") == 0);
+
+	/* Bits 1 and 5: prev_pid and next_pid */
+	trace_seq_reset(&s);
+	tep_record_print_selected_fields(&s, &record, switch_event,
+					 1 << 1 | 1 << 5);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, " prev_pid=1 next_pid=62") == 0);
+	trace_seq_reset(&s);
+	tep_record_print_selected_fields(&s, &record, switch_event, 0);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "") == 0);
+
+	/* target_cpu is printed with the event's "%03d" */
+	cap_record(&record, 3);
+	trace_seq_reset(&s);
+	tep_record_print_fields(&s, &record, wakeup_event);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, " comm=init pid=62 prio=120 target_cpu=000") == 0);
+
+	/* Numeric fields with a given format */
+	cap_record(&record, 1);
+	trace_seq_reset(&s);
+	CU_TEST(tep_print_num_field(&s, "<%llu>", switch_event, "next_pid",
+				    &record, 1) > 0);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "<62>") == 0);
+	trace_seq_reset(&s);
+	CU_TEST(tep_print_num_field(&s, "%llu", switch_event, "nothing",
+				    &record, 0) == -1);
+	CU_TEST(s.len == 0);
+	CU_TEST(tep_print_num_field(&s, "%llu", switch_event, "prev_comm",
+				    &record, 1) == -1);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "prev_comm") != NULL);
+
+	/* Function fields: no function is known at the ip */
+	cap_record(&record, 0);
+	trace_seq_reset(&s);
+	CU_TEST(tep_print_func_field(&s, "[%s]", print_event, "ip",
+				     &record, 1) > 0);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "[0xffffffffb8a70041]") == 0);
+	tep_free(tep);
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	print_event = tep_find_event(tep, CAP_PRINT_ID);
+	CU_TEST_FATAL(print_event != NULL);
+	CU_TEST(tep_register_function(tep, "marker_func", MARKER_FUNC, NULL) == 0);
+	CU_TEST(tep_register_function(tep, "marker_func_end", MARKER_FUNC_END,
+				      NULL) == 0);
+	/* The function and the offset of the ip in it */
+	trace_seq_reset(&s);
+	CU_TEST(tep_print_func_field(&s, "%s", print_event, "ip",
+				     &record, 1) > 0);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "marker_func/0x41") == 0);
+	trace_seq_reset(&s);
+	CU_TEST(tep_print_func_field(&s, "%s", print_event, "nothing",
+				     &record, 1) == -1);
+	trace_seq_terminate(&s);
+	CU_TEST(strstr(s.buffer, "nothing") != NULL);
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1442,4 +1541,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "find event fields", test_field_find);
 	CU_add_test(suite, "get field values", test_field_get_val);
 	CU_add_test(suite, "read number fields", test_read_number_field);
+	CU_add_test(suite, "print fields", test_field_print);
 }
-- 
2.53.0

