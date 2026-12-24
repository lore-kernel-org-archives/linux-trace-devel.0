Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=A2FdOIvMKXm+bI0UZRsIiZnjjap4YkUkxBf5wpAim/ykqPJkvZtOjEefziqFb2Q4Ke4B
	 2VvCvlbGaQiwhRHYjw35SJq+FHq6t9maOVgCQXH8GFotnRsVdjXYkEmIuVvHvgXaWPTKR
	 erlyrZ8xAuMa/4DFflVcZPafihAjeFkE6KqiSKnOdOd54A9D1hxjRyrja8gOSsOLNdbj6
	 D/q03cDTFVVaWcbii9bh17drN9uMbYeAwEROeHQy12dQ13JjUmj+M6Hku4S5NFDO7MyR1
	 oWV14ypdaa06KE8qD5VwCvf4jXzmC1Cgul8rzljtzvemaqcZQxvy/fHjM3qfjEB3T5Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=R0pEq6srINaROC9JGuLm7sCu19EGdGMKvd/BqaK2ICM=;
	b=erWPMUkDWBfpelUJYonFVOSeLywhUJIVZ4gFebRcoUw6QdjC2Tb1eLMO8vvD6ejCl3aH
	 Gt1skGdbu/R+X20wVez7YIhIhhQ2gLOn0Pu0qDI+FScN4qQOaOGeJVsqqDBul21zQMtQ6
	 zVKnzr0hcXWfphXun0SyJd/sfT2nQGFGTBpUuBvthTXjG/GIM5vr741cSvep8stDsJLlY
	 FST21tONa3hkejmnHe0LPll4zFHKmxCCmMqFVQbnRKQu4CfZ49ykUnbh3pxNvRaQ8nb8g
	 WVOB7xNIaHXqor5/IKM/wiAIGnR9uZMu0kLKtrXx6vbETAjgAY61pvO4bc5bpMysXRw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id F28E4606A6AA
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id E51B11F008B4;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huG-14mj;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 57/85] libtraceevent: Skip malformed lines in tep_parse_printk_formats()
Date: Thu, 24 Dec 2026 16:30:49 -0500
Message-ID: <20261224213805.2312680-58-rostedt@goodmis.org>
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

tep_parse_printk_formats() splits each "<addr> : <format>" line with
strtok_r(line, ":", &fmt) and copies the format from fmt + 1, past the
space after the ':'. On a line without a ':', fmt is left at the line's
terminating nul, so fmt + 1 is past the end of the line: the next line,
or, on the last line, past the end of the buffer. The line "bogus" is
then registered as address 0xb with the next line as its format. A line
of only ':' stops the parsing, with the rest of the file ignored, yet
the function returns success.

Find the ':' with strchr() instead. Warn about and skip a line that has
no ':' or no address before it, and go on with the next line. Skip the
space after the ':' only if there is one, so a format right after the
':' keeps its first character.

The new unit test parses lines without a ':', with only ':' and without
the space, and checks the warnings and that the good lines after them
are registered.

Fixes: c449399da5b6 ("libtraceevent: Add the API tep_parse_printk_formats()")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c            | 25 +++++++-------
 utest/traceevent-api-utest.c | 64 ++++++++++++++++++++++++++++++++++++
 2 files changed, 78 insertions(+), 11 deletions(-)

diff --git a/src/event-parse.c b/src/event-parse.c
index d460a205fcc0..d0591fbbf53c 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -1302,7 +1302,6 @@ void tep_print_printk(struct tep_handle *tep)
 int tep_parse_printk_formats(struct tep_handle *tep, const char *buf)
 {
 	unsigned long long addr;
-	char *addr_str;
 	char *printk;
 	char *copy;
 	char *line;
@@ -1314,19 +1313,23 @@ int tep_parse_printk_formats(struct tep_handle *tep, const char *buf)
 	if (!copy)
 		return -1;
 
-	line = strtok_r(copy, "\n", &next);
-	while (line) {
-		addr_str = strtok_r(line, ":", &fmt);
-		if (!addr_str) {
-			tep_warning("printk format with empty entry");
-			break;
+	for (line = strtok_r(copy, "\n", &next); line;
+	     line = strtok_r(NULL, "\n", &next)) {
+		/* "<addr> : <format>" */
+		fmt = strchr(line, ':');
+		if (!fmt || fmt == line) {
+			tep_warning("printk format without %s skipped: %s",
+				    fmt ? "address" : "':'", line);
+			continue;
 		}
-		addr = strtoull(addr_str, NULL, 16);
-		/* fmt still has a space, skip it */
-		printk = strdup(fmt+1);
+		*fmt++ = '\0';
+		addr = strtoull(line, NULL, 16);
+		/* Skip the space after the ':', if there is one */
+		if (*fmt == ' ')
+			fmt++;
+		printk = strdup(fmt);
 		if (!printk)
 			goto out;
-		line = strtok_r(NULL, "\n", &next);
 		tep_register_print_string(tep, printk, addr);
 		free(printk);
 	}
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 3b17718123f7..f9d90d069e63 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -362,6 +362,68 @@ static const char *print_ptr_str(struct tep_handle *tep, struct trace_seq *s,
 	return s->buffer;
 }
 
+static char *capture_stderr(void (*func)(void *), void *data);
+
+struct printk_parse {
+	struct tep_handle	*tep;
+	const char		*buf;
+	int			ret;
+};
+
+static void printk_parse(void *data)
+{
+	struct printk_parse *p = data;
+
+	p->ret = tep_parse_printk_formats(p->tep, p->buf);
+}
+
+/* Malformed lines are warned about and skipped, the others still parsed */
+static void test_parse_printk_formats_bad(void)
+{
+	struct printk_parse p = {
+		/*
+		 * A line without ':' (whose "address" would read as 0xb, and
+		 * whose format would be read from past its end), a line of
+		 * only ':', then good lines. The last has no space after the
+		 * ':' and ends the buffer without a newline.
+		 */
+		.buf = "bogus\n"
+		       "ffffffff81000010 : \"first\"\n"
+		       ":::\n"
+		       "ffffffff81000020 : \"second\"\n"
+		       "ffffffff81000030:\"third\"",
+	};
+	struct trace_seq s;
+	char *out;
+
+	trace_seq_init(&s);
+	p.tep = tep_alloc();
+	CU_TEST_FATAL(p.tep != NULL);
+	tep_set_long_size(p.tep, CAP_LONG_SIZE);
+	tep_set_file_bigendian(p.tep, TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_parse_event(p.tep, ptr_str_format, strlen(ptr_str_format),
+				"test") == 0);
+
+	tep_set_loglevel(TEP_LOG_WARNING);
+	out = capture_stderr(printk_parse, &p);
+	tep_set_loglevel(TEP_LOG_CRITICAL);
+	CU_TEST(p.ret == 0);
+	CU_TEST(out != NULL && strstr(out, "bogus"));
+	CU_TEST(out != NULL && strstr(out, "without address"));
+	free(out);
+
+	CU_TEST(strcmp(print_ptr_str(p.tep, &s, 0xb, false), "b") == 0);
+	CU_TEST(strcmp(print_ptr_str(p.tep, &s, 0xffffffff81000010ULL, false),
+		       "first") == 0);
+	CU_TEST(strcmp(print_ptr_str(p.tep, &s, 0xffffffff81000020ULL, false),
+		       "second") == 0);
+	CU_TEST(strcmp(print_ptr_str(p.tep, &s, 0xffffffff81000030ULL, false),
+		       "third") == 0);
+
+	tep_free(p.tep);
+	trace_seq_destroy(&s);
+}
+
 static void test_parse_printk_formats(void)
 {
 	struct tep_handle *tep;
@@ -3572,6 +3634,8 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "parse bad event formats", test_parse_event_errors);
 	CU_add_test(suite, "parse saved_cmdlines", test_parse_saved_cmdlines);
 	CU_add_test(suite, "parse printk_formats", test_parse_printk_formats);
+	CU_add_test(suite, "parse malformed printk_formats",
+		    test_parse_printk_formats_bad);
 	CU_add_test(suite, "parse last_boot_info", test_parse_last_boot_info);
 	CU_add_test(suite, "load modules", test_load_modules);
 	CU_add_test(suite, "header page information", test_header_page_info);
-- 
2.53.0

