Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=Tunpja2xjy4D+N6pDdirczi8dpp7gpjNi+rorgFTc3GlqcwHVrTwSWsyL0rFh6fZBsGi
	 nxYsY2G7voz+ZPycn5iWx7xdGNVHSr/61U4x2Y827jgdI341uCDny9DwOuSRuwh/gi9Pa
	 NGfPIr00fsCdJ6EbngnoHorOXyJuc4LZXxse/jcUtHPrPlyCiKMUPvZoOtSBBnxscOxO9
	 N4Wo8TlfAu13pJRj9W930iSXsDG2CHVzz2/DmP/GmJLrGoMSLCK8X90WRwpjXrn+3AWMP
	 2EJVqTSH/lPDgoZKLhQ+GuuwSNeYJMMduZ8ZOiI3h4UdP54zsFDJPrIan9qpj5YDnCw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=1CMCsPTnkcmp3KpK614XC/bMK+wM+g+5GAcEUFP2utI=;
	b=Q9IzsyCMYRJ8rn71qww+qkwzDTTbjFRPF7ghi5hfuY+So75KK2uSHH04x6yCK7Y+BJwX
	 GKrlG8PJa46gh94VR3wYjyqSgSv9ar4NSoGYmBTW6D52LsXURmqbEFhlXp/37H+2HVSuF
	 +FI7bwgq7VlYwz3QG/Q8tiOwcByg22gA/Q+b2hfc/DcY935P2KvRAG722Gc01fwkfhMkc
	 2E6MWuidxGwxTKRCjr3NTsSk+xaUi281hom9S+1iHZ+Bqlyq5a+aOeId1BLMewfyjMIZq
	 I9phVE3RIBIdgPCSC53BA9F5lIbpnAsftDw+MAnkrEAuNPovqQ1Z+amlZwk3WPy9PHg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id A5491606A686
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 9346A1F00AE7;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009htI-3ukA;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 45/85] libtraceevent utest: Add tests for trace_seq_putc(), vprintf and do_fprintf
Date: Thu, 24 Dec 2026 16:30:37 -0500
Message-ID: <20261224213805.2312680-46-rostedt@goodmis.org>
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

Test trace_seq_putc(), trace_seq_vprintf() and trace_seq_do_fprintf():
putc returns 1 for each character, also past the initial buffer size;
vprintf returns the number of characters printed and appends them,
also when the buffer has to be expanded; do_fprintf writes the buffer,
terminated or not, to a file and returns the number of characters
written.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 94 ++++++++++++++++++++++++++++++++++++
 1 file changed, 94 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 314fd7b14d5d..b0973e932293 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2660,6 +2660,99 @@ static void test_kbuffer_timestamp(void)
 	test_kbuffer_ts_subbuf(true);
 }
 
+static int seq_vprintf(struct trace_seq *s, const char *fmt, ...)
+{
+	va_list ap;
+	int ret;
+
+	va_start(ap, fmt);
+	ret = trace_seq_vprintf(s, fmt, ap);
+	va_end(ap);
+	return ret;
+}
+
+/* Read back what was written to @fp */
+static char *read_file(FILE *fp)
+{
+	static char buf[16384];
+	size_t n;
+
+	fflush(fp);
+	rewind(fp);
+	n = fread(buf, 1, sizeof(buf) - 1, fp);
+	buf[n] = 0;
+	return buf;
+}
+
+static void test_trace_seq(void)
+{
+	static char big[6000], expect[sizeof(big) + 64];
+	struct trace_seq s;
+	FILE *fp;
+	int i;
+
+	trace_seq_init(&s);
+
+	/* putc returns the number of characters put */
+	for (i = 0; i < 10; i++)
+		CU_TEST(trace_seq_putc(&s, 'a' + i) == 1);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "abcdefghij") == 0);
+
+	/* putc past the initial buffer size */
+	trace_seq_reset(&s);
+	for (i = 0; i < (int)sizeof(big) - 1; i++) {
+		if (trace_seq_putc(&s, '0' + i % 10) != 1)
+			break;
+	}
+	CU_TEST(i == sizeof(big) - 1);
+	trace_seq_terminate(&s);
+	CU_TEST(s.len == sizeof(big) - 1);
+	CU_TEST(strlen(s.buffer) == sizeof(big) - 1);
+	CU_TEST(s.buffer[sizeof(big) - 2] == '0' + (sizeof(big) - 2) % 10);
+
+	/* vprintf returns the number of characters printed */
+	trace_seq_destroy(&s);
+	trace_seq_init(&s);
+	CU_TEST(seq_vprintf(&s, "%s=%d", "pid", 62) == 6);
+	CU_TEST(seq_vprintf(&s, " %llx", 0xffffffffb8600000ULL) == 17);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "pid=62 ffffffffb8600000") == 0);
+
+	/* vprintf of more than fits in the (initial) buffer */
+	memset(big, 'x', sizeof(big) - 1);
+	big[sizeof(big) - 1] = 0;
+	snprintf(expect, sizeof(expect), "pid=62 ffffffffb8600000[%s]%d",
+		 big, 42);
+	CU_TEST(seq_vprintf(&s, "[%s]%d", big, 42) ==
+		(int)strlen(big) + 4);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, expect) == 0);
+
+	/* fprintf prints the buffer (without needing it terminated) */
+	fp = tmpfile();
+	CU_TEST_FATAL(fp != NULL);
+	trace_seq_reset(&s);
+	trace_seq_puts(&s, "hello ");
+	trace_seq_putc(&s, 'w');
+	CU_TEST(trace_seq_do_fprintf(&s, fp) == 7);
+	CU_TEST(strcmp(read_file(fp), "hello w") == 0);
+	fclose(fp);
+
+	fp = tmpfile();
+	CU_TEST_FATAL(fp != NULL);
+	CU_TEST(trace_seq_do_fprintf(&s, fp) == 7);
+	trace_seq_reset(&s);
+	CU_TEST(trace_seq_do_fprintf(&s, fp) == 0);
+	trace_seq_printf(&s, "%s", big);
+	CU_TEST(trace_seq_do_fprintf(&s, fp) == (int)strlen(big));
+	snprintf(expect, sizeof(expect), "hello w%s", big);
+	CU_TEST(strcmp(read_file(fp), expect) == 0);
+	fclose(fp);
+
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2711,4 +2804,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "kbuffer create", test_kbuffer_create);
 	CU_add_test(suite, "kbuffer read", test_kbuffer_read);
 	CU_add_test(suite, "kbuffer timestamps", test_kbuffer_timestamp);
+	CU_add_test(suite, "trace_seq", test_trace_seq);
 }
-- 
2.53.0

