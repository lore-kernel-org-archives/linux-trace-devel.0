Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=FBpVgiBirjw3Qft4AQrqnFfs117vwcjYcSM6B/XgMYthqKDuFwAIIYu1PMk/FwCvtEF0
	 OyHsS+jZurgWXcr0232ke3vH81O9rQu5jk25eGKzZvXEySgmkO22S6n4iNeR2F9JEZvRn
	 93YQTTfgKP80kXcUC9pousEJCed738gWux4+zzwfnKcqW3NQr3tE0J0+QpYsBjA0u1oOL
	 c6uwwWa73sOqUeWe/2Vgvc65dBFBR7Unz8l4aamDSsLoYKR4hjz053BTcGk1AqNR9BKay
	 xS/Xw3M7y6Xy28fBKhk5tm22+OM3hJBBjY8QuueolsAYi6OyG7QfDx6yb2sIJxgvblA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=EL4n1kJYfL503B3x9xOmUrQLYyxL0CtWY6kqRA2pu0U=;
	b=4D85eVOZ59Ez2FaktYO5rqspCzfohPaxnJnT56Q3hbCQ1NYUvI8eFjWxW4k54n+7m8L1
	 kDBCmO/D4ulvWfALRo+yA4FpNjHfUWX0K2jZgFryuxHYzt0A+TdlWcfLcog8JrCWzyOTu
	 bKLNiIZ+pzu2YcqJ5FVr4Obo0KuD6kMDne232UXzAmFaXxQKZLh6PbK79ZZgb1s2BK753
	 Xzdku6Kn2x+RXhIGdcn5tytNFYxxtaIPx5fd/HnBKOBcovFITmKj83OOCdIxr52uaHg0G
	 kpCkA4kuodeWcpl+MERml1WQdUGw0WfutY1fc+TmGctG+Y4JYekxy5lXzZ1Zn8HQsDw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7AA73606A6B3
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 6CD541F00AFE;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvt-3JK4;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 77/85] libtraceevent: Free a filter with a ')' that has no '('
Date: Thu, 24 Dec 2026 16:31:09 -0500
Message-ID: <20261224213805.2312680-78-rostedt@goodmis.org>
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

On a ')', process_filter() returns TEP_ERRNO__UNBALANCED_PAREN with the
filter read so far in *parg, for the process_filter() that read the
'(' to use. When there is no such '(', process_event() gets that error
from the top level process_filter(), and returns it without freeing the
filter: "next_pid == 1)" leaks it. Nothing says what was wrong either.

Free it there, and say that a '(' is missing.

Add such filters to the filter syntax unit test, which fail a check of
the error message, and leak under valgrind, without this change.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           |  9 +++++++++
 utest/traceevent-api-utest.c | 24 ++++++++++++++++++++++++
 2 files changed, 33 insertions(+)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 3e954bb7ae21..db64acd1c477 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1310,6 +1310,15 @@ process_event(struct tep_event *event, const char *filter_str,
 	init_input_buf(event->tep, filter_str, strlen(filter_str));
 
 	ret = process_filter(event, parg, error_str, 0);
+	/*
+	 * A ')' without its '(' returns the filter before it, while a '('
+	 * without its ')' returns no filter, with its error already shown.
+	 */
+	if (ret == TEP_ERRNO__UNBALANCED_PAREN && *parg) {
+		show_error(event->tep, error_str, "Unbalanced number of ')'");
+		free_arg(*parg);
+		*parg = NULL;
+	}
 	if (ret < 0)
 		return ret;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index e38910b76684..915670adf5c4 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2362,6 +2362,8 @@ static void test_filter_syntax(void)
 {
 	struct tep_event_filter *filter;
 	struct tep_handle *tep;
+	char buf[256];
+	int ret;
 
 	tep = cap_tep_alloc();
 	CU_TEST_FATAL(tep != NULL);
@@ -2445,6 +2447,28 @@ static void test_filter_syntax(void)
 	check_filter(tep, "prev_pid == 1 && next_pid & 1 == \"x\"", NULL, 0);
 	check_filter(tep, "next_pid + 1 + 1 == 64", NULL, 0);
 
+	/* A ')' without its '(' */
+	check_filter(tep, "next_pid == 1)", NULL, 0);
+	check_filter(tep, "(next_pid == 62))", NULL, 0);
+	check_filter(tep, "!prev_pid + 1 ) && next_pid == 1", NULL, 0);
+	check_filter(tep, "!(next_pid == 1) )", NULL, 0);
+	/* Each says which one is missing */
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	ret = tep_filter_add_filter_str(filter, "sched_switch: next_pid == 1)");
+	CU_TEST(ret == TEP_ERRNO__UNBALANCED_PAREN);
+	CU_TEST(tep_filter_strerror(filter, ret, buf, sizeof(buf)) == 0 &&
+		strstr(buf, "Unbalanced number of ')'") != NULL);
+	ret = tep_filter_add_filter_str(filter, "sched_switch: (next_pid == 1");
+	CU_TEST(ret == TEP_ERRNO__UNBALANCED_PAREN);
+	CU_TEST(tep_filter_strerror(filter, ret, buf, sizeof(buf)) == 0 &&
+		strstr(buf, "Unbalanced number of '('") != NULL);
+	ret = tep_filter_add_filter_str(filter, "sched_switch: ((next_pid == 1)");
+	CU_TEST(ret == TEP_ERRNO__UNBALANCED_PAREN);
+	CU_TEST(tep_filter_strerror(filter, ret, buf, sizeof(buf)) == 0 &&
+		strstr(buf, "Unbalanced number of '('") != NULL);
+	tep_filter_free(filter);
+
 	/* A bad string compare frees what was parsed (checked by valgrind) */
 	check_filter(tep, "prev_comm < \"ab\"", NULL, 0);
 	check_filter(tep, "prev_comm > 'i'", NULL, 0);
-- 
2.53.0

