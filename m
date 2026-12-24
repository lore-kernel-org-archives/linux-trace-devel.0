Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=h3mpbN3Ven1IHBOSAtShjw3LuOOe8RI4vRr+3f6VQQeMforcHgXxMoYBIWX2FFiO75gv
	 791oaFj5kwemM5tLF7MqFXtQK1i95Ee7F2KVqxkJj9qVgyFXiTm+hjTKfTvSoFl4NaDvq
	 DFfmcv3HXmF2uaDnaU+dAl+f2m5VDLXcw1heqUf0FoAQV4v8+KnR8BWqG+PS6TzysB5a0
	 xRKzX3ZONFDfDob1Ek6i9nloY4irf1xYcEjh3jxpmI7F4i0s2TLY2mLeLz91J3Hdkozjz
	 O/KLmd5yNOlgnKqZuop261PjLFIJpjlHxlKRNVHhy4w8h9tVHKv1+C/EP2B461kJHUQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=xXU51D873tpjfzd7c24QHVkRPY9iwGDTxi3F8eJhQ6c=;
	b=0mbgm6QP4WGFhaKZbZsHI/ePIdmX4YIqbkJjJUdhZkE3/Xks0eCiChDvb38cLbHHNMGN
	 y6pMGTj988+2x3wqAOVXXuPbWQQ69UMnVv8Hn11cJsZz3qdFmDml7gwbHmRtCVuBYpg8o
	 Zx9Ujl9A2R9FWAfd/2g0CYlXFIuzdsKbhdd3ZeqV3UHmbrdB3gUz1bV83lmyZDyiN6BcC
	 UKx2u5lISslc3QwAqK0203zYyjb4l2UfBeRwb1FDauCjNma2BJ3SCzrIBVkKTEYPd6sbh
	 oVwapLOdwUeb2zZ0WGu0Sk1aR2bTcfP3pY/pvBoZ9R3LYi4li+4hfwYAeA0GbSq4quA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 8D9F9606A6B7
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 7EBDF1F01548;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvy-3RMI;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 78/85] libtraceevent: Print a filter string with a double quote in single quotes
Date: Thu, 24 Dec 2026 16:31:10 -0500
Message-ID: <20261224213805.2312680-79-rostedt@goodmis.org>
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

tep_filter_make_string() prints the value of a string compare in double
quotes. A value with a double quote in it, which can be given in single
quotes, as in prev_comm == 'a"b', then prints as prev_comm == "a"b",
which is not the filter that was given, and does not parse.

Print such a value in single quotes.

Add such filters to the filter syntax unit test, which fails 3 checks
without this change.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 27 +++++++++++++++++++++++++--
 utest/traceevent-api-utest.c | 11 +++++++++++
 2 files changed, 36 insertions(+), 2 deletions(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index db64acd1c477..8d453e904126 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -2293,10 +2293,31 @@ out:
 	return str;
 }
 
+/*
+ * Does @str have a @quote not escaped by a '\', which would end a string in
+ * @quote? A string keeps the '\' of an escaped quote, and "\\" escapes
+ * itself, as the tokenizer reads them.
+ */
+static bool has_unescaped(const char *str, char quote)
+{
+	bool escaped = false;
+
+	for (; *str; str++) {
+		if (escaped)
+			escaped = false;
+		else if (*str == '\\')
+			escaped = true;
+		else if (*str == quote)
+			return true;
+	}
+	return false;
+}
+
 static char *str_to_str(struct tep_event_filter *filter, struct tep_filter_arg *arg)
 {
 	char *str = NULL;
 	char *op = NULL;
+	char quote;
 
 	switch (arg->str.type) {
 	case TEP_FILTER_CMP_MATCH:
@@ -2318,8 +2339,10 @@ static char *str_to_str(struct tep_event_filter *filter, struct tep_filter_arg *
 		if (!op)
 			op = "~";
 
-		if (asprintf(&str, "%s %s \"%s\"",
-			 arg->str.field->name, op, arg->str.val) < 0)
+		/* A value with a bare double quote was given in single quotes */
+		quote = has_unescaped(arg->str.val, '"') ? '\'' : '"';
+		if (asprintf(&str, "%s %s %c%s%c", arg->str.field->name, op,
+			     quote, arg->str.val, quote) < 0)
 			str = NULL;
 		break;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 915670adf5c4..ea58bbbf5da1 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2383,6 +2383,17 @@ static void test_filter_syntax(void)
 	check_filter(tep, "prev_comm == 'init'", "prev_comm == \"init\"",
 		     TEP_ERRNO__FILTER_MATCH);
 	check_filter(tep, "COMM == 'i'", "COMM == \"i\"", TEP_ERRNO__FILTER_MISS);
+	/* A string with a double quote prints in single quotes, to parse again */
+	check_filter(tep, "prev_comm == '\"'", "prev_comm == '\"'", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm != 'a\"b'", "prev_comm != 'a\"b'",
+		     TEP_ERRNO__FILTER_MATCH);
+	/* An escaped double quote stays in double quotes, with a ' or not */
+	check_filter(tep, "prev_comm != \"a\\\"b\"", "prev_comm != \"a\\\"b\"",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm != \"it's \\\"x\\\"\"",
+		     "prev_comm != \"it's \\\"x\\\"\"", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm != 'it\\'s \"x\"'", "prev_comm != 'it\\'s \"x\"'",
+		     TEP_ERRNO__FILTER_MATCH);
 
 	/* ~ is a glob match, as in the kernel, and only against a string */
 	check_filter(tep, "prev_comm ~ \"in*\"", "prev_comm ~ \"in*\"",
-- 
2.53.0

