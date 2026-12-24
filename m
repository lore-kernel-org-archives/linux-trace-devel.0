Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=dYvJx6tzA//b/FBCpFkFSRZk0LwWUWnsYz0HB/cIOX6qMlEE5Z3NJYmSF1X0UlQsv2ps
	 lyhkAUr4II5JcWktczMLN99aGOOrsg/pKGWQW+sOgWwJ5W02CrvvZZSWhKX8q6hVivtzQ
	 u3H3gBMPGKqKMjgL7uThafecxX3I2yROwMR4ZE55NmX64bKgLNW2Jyzy6hBadXe09TZsg
	 RJUtgy18+prXISR7+3gu120R+51NvTrpGaoMwX0nLp1V5TKevIDEgA5XxM9yq7tdatNU5
	 XYu38f1mLuAssdTwjuf35onLUtlyXTN3dbfa8j8SyeWt3/eR2bzuLKpArGIXVzxE+ng==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=UQKDI41psEGYHgeu4AwjRfOe+zuPKe/3Kc/fdO1Oxf8=;
	b=wtoGsldshLAX64n7jxTe4XdPHwieRqTMh/mTJp3kaMapDPiU9MKQwkZqA5QCI8a2CsMu
	 WViiT7SwXonBF84t2EtIBd5b6FARC5ZreZ342VQWEKjc5oyJH+RNo9O3UFOAE8rogDciP
	 ZIze/bDiUzM7wWPFZ3mSAdUi5Ovueuq6UdWed9s62lmEgFSvwgPFa86bgqu965ic1rpyW
	 Gg3oV5lE5MeenlMFYFn5ir0sfmxnB+H/8tBuS+kAzZab2MOPNC4ABcWMaF4Y0+jbbUuVs
	 RwhlgD6su5DBLzmFxJHKiBUc/TvghqliQ0j7sMA+Sph7VqEzQhRXZm8tQOPYQ/+WyEg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C66C9606A326
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 710851F000DC;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqE-2znN;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 02/85] libtraceevent utest: Add tests for tep_parse_event()
Date: Thu, 24 Dec 2026 16:29:54 -0500
Message-ID: <20261224213805.2312680-3-rostedt@goodmis.org>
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

Parse the captured sched_switch and sched_wakeup formats with
tep_parse_event() and check that the events are stored in the handle
with their name, system, ID and fields, and that captured records of
both are printed as their raw data says they should be.

Also check the errors: a format without an ID returns
TEP_ERRNO__READ_ID_FAILED, one without fields returns
TEP_ERRNO__READ_FORMAT_FAILED, and neither is added; an event whose
print format can not be parsed is still added (returning 0), marked
TEP_EVENT_FL_FAILED, so that its fields can still be used.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 131 +++++++++++++++++++++++++++++++++++
 1 file changed, 131 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 76377b2a419e..2c01f2dc8c5c 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -28,6 +28,38 @@ static const char header_page_32[] =
 	"\tfield: int overwrite;\toffset:8;\tsize:1;\tsigned:1;\n"
 	"\tfield: char data;\toffset:12;\tsize:4084;\tsigned:1;\n";
 
+/* Expected output of some captured events, worked out from their raw data */
+#define CAP_EV1_SWITCH_INFO	"prev_comm=init prev_pid=1 prev_prio=120 " \
+				"prev_state=S ==> next_comm=init next_pid=62 " \
+				"next_prio=120"
+#define CAP_EV3_WAKEUP_INFO	"comm=init pid=62 prio=120 target_cpu=000"
+#define CAP_MARKER		"hello from capture"
+
+/* The record of the captured event @i (an index into cap_events) */
+static void cap_record(struct tep_record *record, int i)
+{
+	memset(record, 0, sizeof(*record));
+	record->ts = cap_events[i].ts;
+	record->offset = cap_events[i].offset;
+	record->size = cap_events[i].size;
+	record->record_size = cap_events[i].size + 4;
+	/* The event data follows its 4 byte header */
+	record->data = (void *)(cap_subbuf + cap_events[i].offset + 4);
+}
+
+/* Print @fmt of the captured event @i into @s, and terminate it */
+static const char *cap_print(struct tep_handle *tep, struct trace_seq *s,
+			     int i, const char *fmt)
+{
+	struct tep_record record;
+
+	cap_record(&record, i);
+	trace_seq_reset(s);
+	tep_print_event(tep, s, &record, fmt, TEP_PRINT_INFO);
+	trace_seq_terminate(s);
+	return s->buffer;
+}
+
 static void test_parse_header_page(void)
 {
 	struct tep_handle *tep;
@@ -79,6 +111,103 @@ static void test_parse_header_page_old(void)
 	tep_free(tep);
 }
 
+static void test_parse_event(void)
+{
+	struct tep_event *event;
+	struct tep_handle *tep;
+	struct trace_seq s;
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+
+	CU_TEST(tep_parse_event(tep, cap_sched_switch_format,
+				strlen(cap_sched_switch_format),
+				"sched") == 0);
+	CU_TEST(tep_parse_event(tep, cap_sched_wakeup_format,
+				strlen(cap_sched_wakeup_format),
+				"sched") == 0);
+
+	/* The events are stored in the handle */
+	event = tep_find_event(tep, CAP_SCHED_SWITCH_ID);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(strcmp(event->name, "sched_switch") == 0);
+	CU_TEST(strcmp(event->system, "sched") == 0);
+	CU_TEST(event->format.nr_common == 4);
+	CU_TEST(event->format.nr_fields == 7);
+	CU_TEST(!(event->flags & TEP_EVENT_FL_FAILED));
+
+	event = tep_find_event(tep, CAP_SCHED_WAKEUP_ID);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(strcmp(event->name, "sched_wakeup") == 0);
+	CU_TEST(event->format.nr_fields == 4);
+
+	/* And can parse the captured records */
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+	CU_TEST(strcmp(cap_print(tep, &s, 3, "%s"), CAP_EV3_WAKEUP_INFO) == 0);
+
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
+static const char no_id_format[] =
+	"name: no_id\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\n"
+	"print fmt: \"none\"\n";
+
+static const char no_format_format[] =
+	"name: no_format\n"
+	"ID: 900\n"
+	"print fmt: \"none\"\n";
+
+static const char bad_print_format[] =
+	"name: bad_print\n"
+	"ID: 901\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:int val;\toffset:8;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"print fmt: \"val=%d\", REC->val +\n";
+
+static void test_parse_event_errors(void)
+{
+	struct tep_event *event;
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	CU_TEST(tep_parse_event(tep, no_id_format, strlen(no_id_format),
+				"test") == TEP_ERRNO__READ_ID_FAILED);
+	CU_TEST(tep_find_event_by_name(tep, "test", "no_id") == NULL);
+
+	CU_TEST(tep_parse_event(tep, no_format_format,
+				strlen(no_format_format),
+				"test") == TEP_ERRNO__READ_FORMAT_FAILED);
+	CU_TEST(tep_find_event(tep, 900) == NULL);
+
+	/*
+	 * An event whose print format can not be parsed is still added,
+	 * marked as failed, so that its fields can be used.
+	 */
+	CU_TEST(tep_parse_event(tep, bad_print_format,
+				strlen(bad_print_format), "test") == 0);
+	event = tep_find_event(tep, 901);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(event->flags & TEP_EVENT_FL_FAILED);
+	CU_TEST(tep_find_field(event, "val") != NULL);
+
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -92,4 +221,6 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "parse header page", test_parse_header_page);
 	CU_add_test(suite, "parse header page of an old kernel",
 		    test_parse_header_page_old);
+	CU_add_test(suite, "parse event formats", test_parse_event);
+	CU_add_test(suite, "parse bad event formats", test_parse_event_errors);
 }
-- 
2.53.0

