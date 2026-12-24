Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=wPJZUKXcTNzgKdZlLIxzYdqgdvgRdauyb0cKvekqJWonpc6h1mQ8slDBpIhjbLTaWboA
	 xlguWtuxKApM1AOp4Qp7TnIvKBTFH6h9F8tnqsw6y+jsEjvnmLtHm5uYUMVWM5PNKcdki
	 z/iuhjqYGKqUKh/ra4VjOgR5niQpeAUNm1vsedSbHcODVCm6lI3Pwq1LM2EZ9/uxUuonq
	 thf2q2mNl/eUPiIuaEzrL5qRRj66uzRaamlCCJ2e40qw9ivcB6Z4ELIDf+f1hiH/4Anep
	 seyYDU6aHxjkTgRpVc8cVzeYnvOzCFHLYpAgOW1YxreKtwjmxSWnWbQv2BdteHyjRsQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=ud9EH29Q/qUA+FdONbgaUTHGzKnUjJ5h3D0lht9GsXw=;
	b=uH/uiEF+S6goPoMEixD3ZPc0VxZJQsgw+rzmYNvCnpqXgVUJXmi8Z5ORsm8zoDpRkfnC
	 iv9g8VRaVW4FSKLXplNemUvodluUqHalEBE3jivu+fPbBFKIGbTLu/thfPjZVIZ2CqmZo
	 f+AgoB8cgkk8B/aVj4ezE6Zd+xzTgQ7sODkGYclfBgRARBvy+KNZNbBDOQlLsjn3i+aOq
	 TrXcgB8IF6kz3mvjqaAkwLaTBkIFO1bD/vOmCuodz/J/pMzEUWJCIIUVsIsucVPV76JQN
	 +SGkUm+vlgVAiZMR9hxP++lm8ThcEIEclN5T1AXqO0jRb/sZcj+kX6xN2/gJl0YTg2A==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 65D60606A6BF
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 5685A1F00AE9;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvT-2ktw;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 72/85] libtraceevent: Print string values of a filter as strings
Date: Thu, 24 Dec 2026 16:31:04 -0500
Message-ID: <20261224213805.2312680-73-rostedt@goodmis.org>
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

val_to_str() prints a filter value with "%lld" of value.val. For a
string or char value, value.str shares that union, so the address of
the string is printed as a number: "next_pid & \"x\"" prints as
"next_pid & 78119616". tep_filter_make_string() thus returns a filter
that does not parse back to the same one.

Print a string value in double quotes and a char value in single
quotes, as they were given.

Add a filter syntax unit test that checks how filters print and what
they match, starting with these values.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 14 +++++++++-
 utest/traceevent-api-utest.c | 53 ++++++++++++++++++++++++++++++++++++
 2 files changed, 66 insertions(+), 1 deletion(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index e70eb7186ba0..58f9ee8a8d47 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -2057,8 +2057,20 @@ static char *op_to_str(struct tep_event_filter *filter, struct tep_filter_arg *a
 static char *val_to_str(struct tep_event_filter *filter, struct tep_filter_arg *arg)
 {
 	char *str = NULL;
+	int ret;
 
-	if (asprintf(&str, "%lld", arg->value.val) < 0)
+	switch (arg->value.type) {
+	case TEP_FILTER_STRING:
+		ret = asprintf(&str, "\"%s\"", arg->value.str);
+		break;
+	case TEP_FILTER_CHAR:
+		ret = asprintf(&str, "'%s'", arg->value.str);
+		break;
+	default:
+		ret = asprintf(&str, "%lld", arg->value.val);
+		break;
+	}
+	if (ret < 0)
 		str = NULL;
 
 	return str;
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 5d549e5b6f6b..f8901103ce27 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2323,6 +2323,58 @@ static enum tep_errno expected_match(int i)
 	}
 }
 
+/*
+ * Add @str to sched_switch in a new filter. If @print is NULL, check that it
+ * is refused. Otherwise check that it prints as @print and that @match is the
+ * result of matching the captured sched_switch record 1 (prev_comm=init
+ * prev_pid=1 next_pid=62).
+ */
+static void check_filter(struct tep_handle *tep, const char *str,
+			 const char *print, enum tep_errno match)
+{
+	struct tep_event_filter *filter;
+	struct tep_record record;
+	char buf[256];
+	char *out;
+	int ret;
+
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	snprintf(buf, sizeof(buf), "sched_switch: %s", str);
+	ret = tep_filter_add_filter_str(filter, buf);
+	if (!print) {
+		CU_TEST(ret < 0);
+		tep_filter_free(filter);
+		return;
+	}
+	CU_TEST(ret == 0);
+	out = tep_filter_make_string(filter, CAP_SCHED_SWITCH_ID);
+	CU_TEST(out != NULL && strcmp(out, print) == 0);
+	if (out && strcmp(out, print) != 0)
+		printf("\n  filter \"%s\" printed \"%s\" ", str, out);
+	free(out);
+	cap_record(&record, 1);
+	CU_TEST(tep_filter_match(filter, &record) == match);
+	tep_filter_free(filter);
+}
+
+static void test_filter_syntax(void)
+{
+	struct tep_handle *tep;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* Values print as they were given */
+	check_filter(tep, "next_pid & 2", "next_pid & 2", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid & \"x\"", "next_pid & \"x\"",
+		     TEP_ERRNO__NOT_A_NUMBER);
+	check_filter(tep, "next_pid & 'xy'", "next_pid & 'xy'",
+		     TEP_ERRNO__NOT_A_NUMBER);
+
+	tep_free(tep);
+}
+
 static void test_filter(void)
 {
 	struct tep_event_filter *filter, *copy;
@@ -3834,6 +3886,7 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "event handlers", test_event_handler);
 	CU_add_test(suite, "print helper functions", test_print_function);
 	CU_add_test(suite, "event filters", test_filter);
+	CU_add_test(suite, "filter syntax", test_filter_syntax);
 	CU_add_test(suite, "kbuffer create", test_kbuffer_create);
 	CU_add_test(suite, "kbuffer read", test_kbuffer_read);
 	CU_add_test(suite, "kbuffer timestamps", test_kbuffer_timestamp);
-- 
2.53.0

