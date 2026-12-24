Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=vetFSzb7KvKZsnCmlYajHNULLyQMJSm3R66EIabEZ4eMwg+hX6xKt67K75okCawrrJN3
	 3LdDdhVjCU0fFtFs5gamMIR3N95anWOnpqGLxT5DRMRheP1vTizR8gyIESbmWidzwNpLR
	 0vZgC6IspL+9NiKLCd8YwwuQgiTNyxzXhj/i33uPwDNpIhpxhYvL2KUt9cL5qGoeqoAwD
	 bo4v69N+YALkMt+og7clQH9IZmJ8dE6N6XAAjdKGIy4VTwr4GKv+kuzUHUSrwGGjcyNL0
	 0RxVBTUz55Ti+y91n6E7QqDkYlmluAQKYtjH8hVcyIjcee9usoZLpnE6y6GM4T4QwgQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=8nlwacczOX8Ks/vEZx+fOSWOBY5samWVLdHUcctQyXA=;
	b=dXgUsC3YV9sLImapABsWZ2VVc1+gcn5EtyWpO6rFrYouL6Zu/nTcS3G5Iq+hlrQXbrFi
	 J7ZPi4HRKd1pcgxVM+pNejSbeH4oou2LhxWbPLTwd4yCJkY/ZcR5+H3pPfisPSDTPUF41
	 yT/FnwE4gKW06jCW343WuIMLiw+hHOdyo9MLS1cc+oRz0eHUGYe+s3QSwIwNEZIf+p0tW
	 bHnGAbf0c0ZEEhJiU6SVuuUYqWkXI0xXO23cnvgSgN6GtqcPOWey/tqiZzeRH7D4yZUTq
	 h+hp4CMO5euAWEmTp4W4jyBwO6k3kkigMI2qZ8rI+GIlo3dVKDL+FCGCB4Wyqmthhxg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 09B62606A327
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id EF5211F000DB;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrT-19tJ;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 21/85] libtraceevent utest: Add tests for the event field lists
Date: Thu, 24 Dec 2026 16:30:13 -0500
Message-ID: <20261224213805.2312680-22-rostedt@goodmis.org>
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

Test that tep_event_common_fields() and tep_event_fields() return NULL
terminated arrays (freed with free()) of the common and the event
fields of the captured sched_switch and print events, in the order of
the format files, with their offsets, sizes and type flags.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 83 ++++++++++++++++++++++++++++++++++++
 1 file changed, 83 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index e9d86f7f458d..c3c4a3db5db0 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1103,6 +1103,88 @@ static void test_event_list(void)
 	CU_TEST(tep_list_events_copy(NULL, TEP_EVENT_SORT_ID) == NULL);
 }
 
+/* A field as described in a format file */
+struct field_desc {
+	const char	*name;
+	int		offset;
+	int		size;
+	unsigned long	flags;	/* flags that must be set */
+};
+
+static const struct field_desc switch_common_fields[] = {
+	{ "common_type", 0, 2, 0 },
+	{ "common_flags", 2, 1, 0 },
+	{ "common_preempt_count", 3, 1, 0 },
+	{ "common_pid", 4, 4, TEP_FIELD_IS_SIGNED },
+	{ NULL }
+};
+
+static const struct field_desc switch_fields[] = {
+	{ "prev_comm", 8, 16, TEP_FIELD_IS_ARRAY | TEP_FIELD_IS_STRING },
+	{ "prev_pid", 24, 4, TEP_FIELD_IS_SIGNED },
+	{ "prev_prio", 28, 4, TEP_FIELD_IS_SIGNED },
+	{ "prev_state", 32, 8, TEP_FIELD_IS_SIGNED | TEP_FIELD_IS_LONG },
+	{ "next_comm", 40, 16, TEP_FIELD_IS_ARRAY | TEP_FIELD_IS_STRING },
+	{ "next_pid", 56, 4, TEP_FIELD_IS_SIGNED },
+	{ "next_prio", 60, 4, TEP_FIELD_IS_SIGNED },
+	{ NULL }
+};
+
+static const struct field_desc print_fields[] = {
+	{ "ip", 8, 8, TEP_FIELD_IS_LONG },
+	{ "buf", 16, 0, TEP_FIELD_IS_ARRAY | TEP_FIELD_IS_STRING },
+	{ NULL }
+};
+
+static void check_fields(struct tep_format_field **fields,
+			 struct tep_event *event, const struct field_desc *desc)
+{
+	int i;
+
+	CU_TEST_FATAL(fields != NULL);
+	for (i = 0; desc[i].name; i++) {
+		CU_TEST_FATAL(fields[i] != NULL);
+		CU_TEST(strcmp(fields[i]->name, desc[i].name) == 0);
+		CU_TEST(fields[i]->offset == desc[i].offset);
+		CU_TEST(fields[i]->size == desc[i].size);
+		CU_TEST((fields[i]->flags & desc[i].flags) == desc[i].flags);
+		CU_TEST(fields[i]->event == event);
+	}
+	CU_TEST(fields[i] == NULL);
+}
+
+static void test_event_fields(void)
+{
+	struct tep_format_field **fields;
+	struct tep_handle *tep;
+	struct tep_event *event;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	event = tep_find_event(tep, CAP_SCHED_SWITCH_ID);
+	CU_TEST_FATAL(event != NULL);
+	fields = tep_event_common_fields(event);
+	check_fields(fields, event, switch_common_fields);
+	free(fields);
+	fields = tep_event_fields(event);
+	check_fields(fields, event, switch_fields);
+	CU_TEST(fields[1]->arraylen == 0);
+	CU_TEST(fields[0]->arraylen == 16);
+	free(fields);
+
+	event = tep_find_event(tep, CAP_PRINT_ID);
+	CU_TEST_FATAL(event != NULL);
+	fields = tep_event_common_fields(event);
+	check_fields(fields, event, switch_common_fields);
+	free(fields);
+	fields = tep_event_fields(event);
+	check_fields(fields, event, print_fields);
+	free(fields);
+
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1137,4 +1219,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "get events", test_event_get);
 	CU_add_test(suite, "find events", test_event_find);
 	CU_add_test(suite, "list events", test_event_list);
+	CU_add_test(suite, "event field lists", test_event_fields);
 }
-- 
2.53.0

