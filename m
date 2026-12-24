Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=2Rvl/kPU37wHyK9sDQ16xMCGFyIn9ZcPrjXAcaJhGhHQL2kJwBeLjXmh2N9syOqW6yfI
	 mEO0n2YyNMUnimM19nm0h0UBlA2l8PJd3K2SPC0bt+3v0j4TQqBagKSj6oESKAQxjsNoI
	 zWAVg/Oz0QvM1aoyWWY6wvN9ww1wLe9rBGyNz5uuKUMm6AwpBYYUzllSgHKdU/Zb/HIXz
	 JnfHI601yzv1jdJZPG/zoFpkA3Xp3bxTnUpO6bRMnHcbge6yapgWI5fvT/Y0w6xS9bYnC
	 tYxAjpycr/xM2XdZUD78Gwz5KnJrXfflwcZ1yAFtiM4qBA4wg7dXlrj2R3rK/pam44Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=iShpv2Y2+DIV++KQb6purXbc0IBQlDRtKZwJsEM0xFc=;
	b=syVGlb+FRv4aD7QBRbASDHKDAZYsFcHJNhjA3oy5AGKVycc5EsLjGMIZIPndXqpgANbB
	 ByR7bNkI7ps6HUJDRqGhD8/L991og3wwIYc8c9xWtQRtCqYfF2HQg2EG1YFFFS8g4mbh5
	 XXmMLPLCAhYZtJm7fSSHAN0aFq/45zUDFJ1FiHk8hN10rsZZobGrAup2biiuUw+ptUR8K
	 JzpqljiNsIEF7uptbICkmpn12XuGekIMxou+6kwVgix0j83rOGHFfoDNX2wwFePdSY2D8
	 c2JI11TuH7xncbAgDEy7fsZX2dPozyiO7chPFkijkC2+21D9A+zr3gsYi7uOOioH56w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 91A41606A69C
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 72EE31F00AE9;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsp-3F5o;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 39/85] libtraceevent utest: Add tests for event filters
Date: Thu, 24 Dec 2026 16:30:31 -0500
Message-ID: <20261224213805.2312680-40-rostedt@goodmis.org>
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

Test the filter API: tep_filter_alloc(), tep_filter_free(),
tep_filter_add_filter_str(), tep_filter_match(), tep_event_filtered(),
tep_filter_make_string(), tep_filter_copy(), tep_filter_compare(),
tep_filter_remove_event(), tep_filter_reset() and tep_filter_strerror().

With filters on the captured sched_switch (next_pid == 62) and
sched_wakeup (comm == "rcu_preempt" || prio < 110) events, every
captured record matches, misses or has no filter as its raw data says;
the filters made into strings give equal filters back, copies are
equal and match the same records, filters on common fields work, and
removing and resetting filters is seen by the other functions. A
comparison with an unknown field is false, unknown events and syntax
errors (including filters that end in the middle of an expression)
fail with errors that tep_filter_strerror() describes, and the filter
holds a reference to its handle.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 159 +++++++++++++++++++++++++++++++++++
 1 file changed, 159 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index a0aa6b665faf..d1cac9f234d9 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2193,6 +2193,164 @@ static void test_print_function(void)
 	trace_seq_destroy(&s);
 }
 
+/* The result tep_filter_match() should give for captured record @i */
+static enum tep_errno expected_match(int i)
+{
+	const unsigned char *data = cap_data(i);
+
+	switch (cap_events[i].type) {
+	case CAP_SCHED_SWITCH_ID:
+		/* next_pid == 62 */
+		return cap_le32(data + 56) == 62 ? TEP_ERRNO__FILTER_MATCH :
+						   TEP_ERRNO__FILTER_MISS;
+	case CAP_SCHED_WAKEUP_ID:
+		/* comm == "rcu_preempt" || prio < 110 */
+		return strcmp((const char *)data + 8, "rcu_preempt") == 0 ||
+			(int)cap_le32(data + 28) < 110 ?
+			TEP_ERRNO__FILTER_MATCH : TEP_ERRNO__FILTER_MISS;
+	default:
+		return TEP_ERRNO__FILTER_NOT_FOUND;
+	}
+}
+
+static void test_filter(void)
+{
+	struct tep_event_filter *filter, *copy;
+	int matches[2] = { 0, 0 };
+	struct tep_record record;
+	struct tep_handle *tep;
+	enum tep_errno ret;
+	char buf[256];
+	char *str;
+	int i;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	/* The filter holds a reference to the handle */
+	CU_TEST(tep_get_ref(tep) == 2);
+
+	cap_record(&record, 1);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__NO_FILTER);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 0);
+	CU_TEST(tep_filter_make_string(filter, CAP_SCHED_SWITCH_ID) == NULL);
+
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched/sched_switch: next_pid == 62") == 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_wakeup: comm == \"rcu_preempt\" || prio < 110") == 0);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 1);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_WAKEUP_ID) == 1);
+	CU_TEST(tep_event_filtered(filter, CAP_PRINT_ID) == 0);
+
+	/* Every captured record, against what its raw data says */
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		cap_record(&record, i);
+		ret = tep_filter_match(filter, &record);
+		CU_TEST(ret == expected_match(i));
+		if (ret == TEP_ERRNO__FILTER_MATCH)
+			matches[cap_events[i].type == CAP_SCHED_WAKEUP_ID]++;
+	}
+	/* 2 switches to pid 62, 6 wakeups of rcu_preempt, 1 of pr/ttyS0 */
+	CU_TEST(matches[0] == 2);
+	CU_TEST(matches[1] == 7);
+
+	/* The filters as strings, which give the same filter back */
+	str = tep_filter_make_string(filter, CAP_SCHED_SWITCH_ID);
+	CU_TEST_FATAL(str != NULL);
+	CU_TEST(strstr(str, "next_pid") && strstr(str, "62"));
+	copy = tep_filter_alloc(tep);
+	CU_TEST_FATAL(copy != NULL);
+	snprintf(buf, sizeof(buf), "sched_switch: %s", str);
+	free(str);
+	CU_TEST(tep_filter_add_filter_str(copy, buf) == 0);
+	str = tep_filter_make_string(filter, CAP_SCHED_WAKEUP_ID);
+	CU_TEST_FATAL(str != NULL);
+	CU_TEST(strstr(str, "rcu_preempt") && strstr(str, "110"));
+	snprintf(buf, sizeof(buf), "sched_wakeup: %s", str);
+	free(str);
+	CU_TEST(tep_filter_compare(filter, copy) == 0);
+	CU_TEST(tep_filter_add_filter_str(copy, buf) == 0);
+	CU_TEST(tep_filter_compare(filter, copy) == 1);
+
+	/* Copies */
+	tep_filter_reset(copy);
+	CU_TEST(tep_event_filtered(copy, CAP_SCHED_SWITCH_ID) == 0);
+	CU_TEST(tep_filter_compare(filter, copy) == 0);
+	CU_TEST(tep_filter_copy(copy, filter) == 0);
+	CU_TEST(tep_filter_compare(filter, copy) == 1);
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		cap_record(&record, i);
+		CU_TEST(tep_filter_match(copy, &record) == expected_match(i));
+	}
+
+	/* A different filter on the same event */
+	CU_TEST(tep_filter_add_filter_str(copy,
+			"sched_switch: next_pid == 63") == 0);
+	CU_TEST(tep_filter_compare(filter, copy) == 0);
+
+	/* Filtering on a common field */
+	CU_TEST(tep_filter_add_filter_str(copy, "ftrace/print: common_pid == 1") == 0);
+	cap_record(&record, 0);
+	CU_TEST(tep_filter_match(copy, &record) == TEP_ERRNO__FILTER_MATCH);
+
+	/* Removing the filter of an event */
+	CU_TEST(tep_filter_remove_event(filter, CAP_SCHED_SWITCH_ID) == 1);
+	CU_TEST(tep_filter_remove_event(filter, CAP_SCHED_SWITCH_ID) == 0);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 0);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_WAKEUP_ID) == 1);
+	cap_record(&record, 1);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_NOT_FOUND);
+	cap_record(&record, 6);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MATCH);
+
+	/* Resetting removes them all */
+	tep_filter_reset(filter);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_WAKEUP_ID) == 0);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__NO_FILTER);
+	CU_TEST(tep_filter_remove_event(filter, CAP_SCHED_WAKEUP_ID) == 0);
+	CU_TEST(tep_filter_compare(filter, copy) == 0);
+	tep_filter_reset(copy);
+	CU_TEST(tep_filter_compare(filter, copy) == 1);
+
+	/* Unknown fields make the comparison false */
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: nothing == 1") == 0);
+	str = tep_filter_make_string(filter, CAP_SCHED_SWITCH_ID);
+	CU_TEST(str && strcmp(str, "FALSE") == 0);
+	free(str);
+	cap_record(&record, 1);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MISS);
+	CU_TEST(tep_filter_remove_event(filter, CAP_SCHED_SWITCH_ID) == 1);
+
+	/* Errors */
+	ret = tep_filter_add_filter_str(filter, "no_such_event: pid == 1");
+	CU_TEST(ret == TEP_ERRNO__EVENT_NOT_FOUND);
+	CU_TEST(tep_filter_strerror(filter, ret, buf, sizeof(buf)) == 0);
+	CU_TEST(strlen(buf) > 0);
+	ret = tep_filter_add_filter_str(filter, "sched_switch: next_pid ==");
+	CU_TEST(ret < 0);
+	CU_TEST(tep_filter_strerror(filter, ret, buf, sizeof(buf)) == 0);
+	CU_TEST(strlen(buf) > 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 &&") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 && prev_pid ==") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: (next_pid == 1 && prev_pid ==)") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid = 1") < 0);
+	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 0);
+	CU_TEST(tep_filter_strerror(filter, 0, buf, sizeof(buf)) == -1);
+
+	tep_filter_free(copy);
+	tep_filter_free(filter);
+	CU_TEST(tep_get_ref(tep) == 1);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2240,4 +2398,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "register print strings", test_register_print_string);
 	CU_add_test(suite, "event handlers", test_event_handler);
 	CU_add_test(suite, "print helper functions", test_print_function);
+	CU_add_test(suite, "event filters", test_filter);
 }
-- 
2.53.0

