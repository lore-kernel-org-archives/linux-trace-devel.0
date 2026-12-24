Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=KR3qVvW0qJCWgE3g7CrJDQb5gltIH7G9WIMVDc7vIY1rc7uJPL87D0irnuTLl/4EKnxL
	 lQFduascKWba6xDKXAYBJNLYOWtg+dx0euqqoVlHddqlxcifnYt2UZVWYh67/ioFUvyec
	 Hi9EMVDHfbEE75ZxVDpnqh6TYARM0ClLpjXtLTNrqij0W73tNfCvl/6TP16D/qfoW/XK7
	 Uej9NtNefsnVh8HvhjxKU51WqDwVXfNelQs4WvEOVR4bI6Trbk2lw27S2YWLauRizQUGA
	 53lE2BEocxiwlKzt5O2bYKo3wlrlfxzfS0xXWyd7sw0nI+kpyidNmRz5ZwfhjZmUihA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=esBnhTv5lJZymzD9pU4OXjwdHj43IfZyXq+1NFU6L9c=;
	b=1b2WNCdxJ2iDRwNoUfK5yUaISFAlIb02+hjZ3CLj1yPOJtdlM/WXve4w9BXBZJveHm/j
	 eUm0ahwFvEIhxm6Jt3MZ/2FrHKI7pRFtjDE0ehR1nx/OSOWAvq0Stx6Tk3Qbw+GXJxFcH
	 ufG8zkcqorcnlcy9VQZsFdaFCILoXpCCP1T3XQhiEBobbwTzqeWTsCEzmXVYIx252FFok
	 eXjW7Qkc0AP9AFB1J60blD5Z6UYu/zDe5+DyApqhb/mh84wEpvX2C69fyJNMf9Ac5BQ7n
	 f+PDZevMHuzy8qT8DS+vmvJbJL2s7sMeRDDnX2Yv5IF0Cbp36hplOCUz2EPOHdCdIZg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 31F8B606A33F
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 219CA1F000DB;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrs-1uLt;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 27/85] libtraceevent utest: Add tests for reading the common fields of records
Date: Thu, 24 Dec 2026 16:30:19 -0500
Message-ID: <20261224213805.2312680-28-rostedt@goodmis.org>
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

Test that tep_data_type(), tep_data_pid(), tep_data_preempt_count() and
tep_data_flags() return the common fields of every captured record as
decoded from the raw data, that the flags of a wakeup from a hard
interrupt have TRACE_FLAG_IRQS_OFF and TRACE_FLAG_HARDIRQ set, and that
they return a negative number when the handle has no event formats to
find the common fields in.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 38 ++++++++++++++++++++++++++++++++++++
 1 file changed, 38 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index b27c39adc70e..3c7094ebc38d 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1503,6 +1503,43 @@ static void test_field_print(void)
 	trace_seq_destroy(&s);
 }
 
+static void test_record_parse(void)
+{
+	struct tep_record record;
+	struct tep_handle *tep;
+	int i;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* The common fields of every captured record */
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		cap_record(&record, i);
+		CU_TEST(tep_data_type(tep, &record) == cap_events[i].type);
+		CU_TEST(tep_data_pid(tep, &record) == cap_events[i].pid);
+		CU_TEST(tep_data_preempt_count(tep, &record) ==
+			cap_events[i].preempt_count);
+		CU_TEST(tep_data_flags(tep, &record) == cap_events[i].flags);
+	}
+
+	/* Event 3 is a wakeup from hard interrupt context, irqs off */
+	cap_record(&record, 3);
+	CU_TEST(tep_data_flags(tep, &record) & TRACE_FLAG_IRQS_OFF);
+	CU_TEST(tep_data_flags(tep, &record) & TRACE_FLAG_HARDIRQ);
+	CU_TEST(!(tep_data_flags(tep, &record) & TRACE_FLAG_SOFTIRQ));
+	tep_free(tep);
+
+	/* No event formats to find the common fields in */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	cap_record(&record, 1);
+	CU_TEST(tep_data_type(tep, &record) < 0);
+	CU_TEST(tep_data_pid(tep, &record) < 0);
+	CU_TEST(tep_data_preempt_count(tep, &record) < 0);
+	CU_TEST(tep_data_flags(tep, &record) < 0);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1542,4 +1579,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "get field values", test_field_get_val);
 	CU_add_test(suite, "read number fields", test_read_number_field);
 	CU_add_test(suite, "print fields", test_field_print);
+	CU_add_test(suite, "parse record common fields", test_record_parse);
 }
-- 
2.53.0

