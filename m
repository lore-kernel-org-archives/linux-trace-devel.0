Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=psgq7lQLulM0idWMSDc0vBDC+6tooQLN8rZgPhsOQbrumL0QG+JFUzbMnNErbeEzmZpa
	 8/LvengxOw23CYjNTlNEzZn2q2jXDqTUEOQKNohv5Bk/ca43Cmvsg6/Skx4N3HZU33hh2
	 JmJqAqOX9l6b49buw0zpCYUpjtAN7LXV1qGvR7fNBf+GGKijzV2ZXNhjhSbrqoPNnx5ax
	 G0eswFyOUqVxqvSl9LqIK3gukNWWEOTsi8A7/5YVnVShi8bBfTAvBR2/Ftofc92lGCtRO
	 sMFVkxKMBNjIHyfqSD9ouEPf2TYPFJEYkR2KvktuitFOI5xusP5Z2pX0+AJ2xNFy4Nw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=cnUbWBqZ+MtgkvcT17eOrHlNWPUArphJrH5PQyhb3s4=;
	b=xmAau5ng4Sum7iY1i8lJ2oa4uJqHJougLuiSE6EAwi2jZ/y4kTNP7KK6mIVlC73AX+mu
	 NvRqSZkUSmv76qZKfmGe8DTA0jIYy94h/g9hWzofzmmMnnJtN+pz/96vT9Fo+u1zhPgCY
	 +tr1DfzxGwRygvJ4XAd7+GHMXtL7CJd6zGQGBdPLfAZ0fxtdJQZCnCSrsWnsiyIax5vRw
	 t2F+x32NXNvkZpUwS4n3aV5dZOBvHMg9qTPP6BJynhdqQehNvQ3c+sqSGtVUjtKRW/mQS
	 iVylY4S0ULO+8z0cuDiQGUAhX6FMYrf7FpgAz1qh2rfENMDZhU2XU5cNxz2NxjJZmrA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2AE0C606A68A
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id F2FD51F000E7;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrX-1Gyu;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 22/85] libtraceevent utest: Add tests for tep_find_common_field() and tep_find_field()
Date: Thu, 24 Dec 2026 16:30:14 -0500
Message-ID: <20261224213805.2312680-23-rostedt@goodmis.org>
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

Test that with the captured sched_wakeup format, tep_find_common_field()
finds only common fields, tep_find_field() only the event's own fields,
tep_find_any_field() both, each giving the field of the format, and
that names of other events' fields, unknown names and prefixes of
names are not found.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 37 ++++++++++++++++++++++++++++++++++++
 1 file changed, 37 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index c3c4a3db5db0..f4e6c32f761e 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1185,6 +1185,42 @@ static void test_event_fields(void)
 	tep_free(tep);
 }
 
+static void test_field_find(void)
+{
+	struct tep_format_field *field;
+	struct tep_handle *tep;
+	struct tep_event *event;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	event = tep_find_event(tep, CAP_SCHED_WAKEUP_ID);
+	CU_TEST_FATAL(event != NULL);
+
+	/* Common fields */
+	field = tep_find_common_field(event, "common_pid");
+	CU_TEST_FATAL(field != NULL);
+	CU_TEST(strcmp(field->name, "common_pid") == 0);
+	CU_TEST(field->offset == 4 && field->size == 4);
+	CU_TEST(tep_find_any_field(event, "common_pid") == field);
+	CU_TEST(tep_find_field(event, "common_pid") == NULL);
+
+	/* Event fields */
+	field = tep_find_field(event, "target_cpu");
+	CU_TEST_FATAL(field != NULL);
+	CU_TEST(strcmp(field->name, "target_cpu") == 0);
+	CU_TEST(field->offset == 32 && field->size == 4);
+	CU_TEST(tep_find_any_field(event, "target_cpu") == field);
+	CU_TEST(tep_find_common_field(event, "target_cpu") == NULL);
+
+	/* Fields of other events or that do not exist */
+	CU_TEST(tep_find_field(event, "next_pid") == NULL);
+	CU_TEST(tep_find_common_field(event, "common_nothing") == NULL);
+	CU_TEST(tep_find_any_field(event, "") == NULL);
+	CU_TEST(tep_find_field(event, "target") == NULL);
+
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1220,4 +1256,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "find events", test_event_find);
 	CU_add_test(suite, "list events", test_event_list);
 	CU_add_test(suite, "event field lists", test_event_fields);
+	CU_add_test(suite, "find event fields", test_field_find);
 }
-- 
2.53.0

