Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=X4Vo2rsf1RabeelqY5JISYvWTa6oED5n+m0WYgKq35ZBuyqQGZiC/4s4H+MUxkHxpFQC
	 SvW7n8mU2H57JqS3gZlo0cqkSmXdOelUol5WZwKAx3f9yJx0rdn+cRTmpQrgIqlarwCow
	 nzVWqQcHbloMgyx4OqR9pnNF8bnk1Cf0dFLv468F4Qr2lL7UPi84uEoh3nzHvIuttxwdI
	 gjs0XWrx7+Y9u/TpXtWtiyTqzaJCsqMQdjbK977G+oyaU6KRZn4GhLtMDFbpXgJOkd+Kc
	 eAOg+wOSL8w6qaPM7Fv3e+/6O3ZYGxpeyp2jjO4udcxiZ9x9bN2MbbuHGX2/9FD5efw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=bpYyIM+2I9ZgpDaov/tWO0ufLHFQt1lcBTehF5scyNo=;
	b=OBsCJg8nZY6KtpOhULkoUWZs2rDjBM3G4JyYQ8q7ozSsne1RNjn0OctAiaIsj7Se1LJ0
	 Fx/+HglAMfGq7YG6ArViEWvpu6MmlnkIqGyvE9J//UalP222XM4HmhURwvznDYuCRXXB4
	 QKIkLxQSSe4FslzyK6fo4huK4+Gd97somvni7BklPORDGBT9+QLTmbXN2Z4dvQXlFwrCH
	 PnKf+JX9uo7k/xL3MwgsvOSf4McxZscBj26d//DEh5D5lhe4Nia9iJh3mtUgcnKM0OGec
	 fdbwxuQ5nNQPGUNr2Lu83JxTa1EWjXzvhFiVPpf3VlpO4q/GSt6DcVr6HwMe5u+Fusg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2AC97606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id D73FB1F00AEB;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrH-0oVy;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 18/85] libtraceevent utest: Add tests for finding events
Date: Thu, 24 Dec 2026 16:30:10 -0500
Message-ID: <20261224213805.2312680-19-rostedt@goodmis.org>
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

Test tep_find_event(), tep_find_event_by_name(),
tep_find_event_by_record() and tep_record_is_event() with the captured
formats and records: events are found by ID, by system and name, by
name only, and by record (the record's event is the one decoded from
its raw data); unknown IDs and names, a name in the wrong system and a
record with a negative size give NULL; an event of the same name in
another system is told apart by its system.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 76 ++++++++++++++++++++++++++++++++++++
 1 file changed, 76 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index b7d98b6bec8a..aaf5d4bec465 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -947,6 +947,81 @@ static void test_event_get(void)
 	CU_TEST(tep_get_event(NULL, 0) == NULL);
 }
 
+static const char other_print_format[] =
+	"name: print\n"
+	"ID: 600\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:int val;\toffset:8;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"print fmt: \"val=%d\", REC->val\n";
+
+static void test_event_find(void)
+{
+	struct tep_event *switch_event, *wakeup_event, *print_event, *event;
+	struct tep_record record;
+	struct tep_handle *tep;
+	int i;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* By ID */
+	switch_event = tep_find_event(tep, CAP_SCHED_SWITCH_ID);
+	CU_TEST_FATAL(switch_event != NULL);
+	CU_TEST(strcmp(switch_event->name, "sched_switch") == 0);
+	wakeup_event = tep_find_event(tep, CAP_SCHED_WAKEUP_ID);
+	CU_TEST_FATAL(wakeup_event != NULL);
+	CU_TEST(strcmp(wakeup_event->name, "sched_wakeup") == 0);
+	print_event = tep_find_event(tep, CAP_PRINT_ID);
+	CU_TEST_FATAL(print_event != NULL);
+	CU_TEST(strcmp(print_event->name, "print") == 0);
+	CU_TEST(tep_find_event(tep, 115) == NULL);
+	CU_TEST(tep_find_event(tep, 0) == NULL);
+
+	/* By name */
+	CU_TEST(tep_find_event_by_name(tep, "sched", "sched_switch") ==
+		switch_event);
+	CU_TEST(tep_find_event_by_name(tep, NULL, "sched_wakeup") ==
+		wakeup_event);
+	CU_TEST(tep_find_event_by_name(tep, "ftrace", "print") == print_event);
+	CU_TEST(tep_find_event_by_name(tep, "sched", "print") == NULL);
+	CU_TEST(tep_find_event_by_name(tep, NULL, "sched_waking") == NULL);
+	CU_TEST(tep_find_event_by_name(tep, "ftrace", "print") == print_event);
+
+	/* The same name in another system */
+	CU_TEST(tep_parse_event(tep, other_print_format,
+				strlen(other_print_format), "other") == 0);
+	event = tep_find_event_by_name(tep, "other", "print");
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(event->id == 600);
+	CU_TEST(tep_find_event_by_name(tep, "ftrace", "print") == print_event);
+	CU_TEST(tep_find_event_by_name(tep, "other", "print") == event);
+
+	/* By record: the events of the captured records */
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		cap_record(&record, i);
+		event = tep_find_event_by_record(tep, &record);
+		CU_TEST_FATAL(event != NULL);
+		CU_TEST(event->id == cap_events[i].type);
+		CU_TEST(tep_record_is_event(&record, event));
+		CU_TEST(tep_record_is_event(&record, switch_event) ==
+			(cap_events[i].type == CAP_SCHED_SWITCH_ID));
+		CU_TEST(tep_record_is_event(&record, wakeup_event) ==
+			(cap_events[i].type == CAP_SCHED_WAKEUP_ID));
+	}
+
+	/* A record with a negative size */
+	cap_record(&record, 0);
+	record.size = -1;
+	CU_TEST(tep_find_event_by_record(tep, &record) == NULL);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -979,4 +1054,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "error strings", test_strerror);
 	CU_add_test(suite, "log level", test_loglevel);
 	CU_add_test(suite, "get events", test_event_get);
+	CU_add_test(suite, "find events", test_event_find);
 }
-- 
2.53.0

