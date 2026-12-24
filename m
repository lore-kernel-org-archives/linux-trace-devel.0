Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=z6j5rsYrhGIK1wYvw59iLt2+8ExMEuC5wZDdBqUTx7wPE4+/TMBGP5IbnEWLwWNxsrR+
	 BdsXNsIhb1bIdkN80WB4XAb84kIqNZNPS3Qf89zELT4iWTsZl8WiWLJIl2nB/7reOGIb0
	 CWtUtZn2QCqUHgXNjpc+AHMIo3HpgbF3ldjD+i5U5H+cVCcNICyLaZHWKt/e/RazHCJBa
	 vHcrpYGhLHGd+jLYlBbFc9duTM4q5L6ioc4fYvTbC5Kig5APLXYzJ5edZfoGE2uiGM/Jq
	 PqmG+hak8ijp7MsUtldFebEFA2bhutqlXkYQchmM6uTlQlitZVKMzPpmVcrMShdJAQg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=RclkLX6Gt15FrAwe+3ZKearSj8czmMXTspcx7czUMFE=;
	b=1o6V+lrSejhuQclV7jC6OU8pe/IBlgn34Z8HKkZOPbM4QT5fMsFIE+hI0xyP/IIvyPRk
	 YCfFYYFNujKhVNgdqdQQlvQazaqErvA+q2WLTb4/rw+qRA6JSJQF8XvZ9TsRQuqoIcXb5
	 sR/HJaBQtUVk7BDa+YhEtydoX2nfqmbfqlYvhUDctMFIoYCocW7CIH7OzdtEy39kPVwsI
	 k3u8XMqO3W8EzlpSZc//e8ZV/KpXjlPZkZ6lSUrSJun+MrGRC46NeqY89jP18mzcfM2wt
	 M5AUAXElVV66iHAksGW547Ff5F3F3ZFZ3AOMeil4zKd46glIBhiK2E+mFM+Jkn42tpA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 1843B606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 0946E1F00AE9;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hub-1VO4;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 61/85] libtraceevent utest: Add tests for tep_btf_print_args()
Date: Thu, 24 Dec 2026 16:30:53 -0500
Message-ID: <20261224213805.2312680-62-rostedt@goodmis.org>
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

Test tep_btf_print_args() with the BTF blob of the prototype test:
without BTF, with 8 and 4 byte arguments, a negative int, a compiler made
copy of the function, fewer and more values than parameters, a function
without parameters, a function and a type that are not found, and the
failures for a bad size and a NULL function name.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 80 ++++++++++++++++++++++++++++++++++++
 1 file changed, 80 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index f9d90d069e63..1359f1c1f19b 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -3035,6 +3035,85 @@ static char *btf_load_magic(struct tep_handle *tep, struct btf_blob *blob,
 	return out;
 }
 
+/* Print @nmem of @args of @func into @s, return what was printed */
+static const char *btf_print(struct tep_handle *tep, struct trace_seq *s,
+			     void *args, int nmem, int size, const char *func,
+			     int *ret)
+{
+	trace_seq_reset(s);
+	*ret = tep_btf_print_args(tep, s, args, nmem, size, func);
+	trace_seq_terminate(s);
+	return s->buffer;
+}
+
+static void test_btf_print_args(void)
+{
+	struct btf_blob blob = {
+		.magic = 0xeb9f,
+		.version = 1,
+		.hdr_len = offsetof(struct btf_blob, types),
+		.type_off = 0,
+		.type_len = sizeof(btf_types),
+		.str_off = sizeof(btf_types),
+		.str_len = sizeof(btf_strings),
+	};
+	unsigned long long args[] = { 0xffff8880deadbeefULL, -3ULL, 7 };
+	unsigned int args32[] = { 0xdeadbeef, -3U };
+	struct tep_handle *tep;
+	struct trace_seq s;
+	int ret;
+
+	memcpy(blob.types, btf_types, sizeof(btf_types));
+	memcpy(blob.strings, btf_strings, sizeof(btf_strings));
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* No BTF: the values in hex, without "0x" */
+	CU_TEST(strcmp(btf_print(tep, &s, args, 2, 8, "test_func", &ret),
+		       "ffff8880deadbeef, fffffffffffffffd") == 0);
+	CU_TEST(ret == 0);
+
+	CU_TEST_FATAL(tep_load_btf(tep, &blob, sizeof(blob)) == 0);
+
+	/* name=value: pointers in hex, signed ints in decimal */
+	CU_TEST(strcmp(btf_print(tep, &s, args, 2, 8, "test_func", &ret),
+		       "name=0xffff8880deadbeef, count=-3") == 0);
+	CU_TEST(ret == 0);
+	CU_TEST(strcmp(btf_print(tep, &s, args32, 2, 4, "test_func", &ret),
+		       "name=0xdeadbeef, count=-3") == 0);
+	/* A compiler made copy */
+	CU_TEST(strcmp(btf_print(tep, &s, args, 2, 8, "test_func.isra.0", &ret),
+		       "name=0xffff8880deadbeef, count=-3") == 0);
+	/* Fewer values than parameters, and more */
+	CU_TEST(strcmp(btf_print(tep, &s, args, 1, 8, "test_func", &ret),
+		       "name=0xffff8880deadbeef, ...") == 0);
+	CU_TEST(strcmp(btf_print(tep, &s, args, 3, 8, "test_func", &ret),
+		       "name=0xffff8880deadbeef, count=-3") == 0);
+	CU_TEST(strcmp(btf_print(tep, &s, args, 3, 8, "test_void", &ret),
+		       "") == 0);
+	CU_TEST(ret == 0);
+
+	/* Not found: the values in hex */
+	CU_TEST(strcmp(btf_print(tep, &s, args, 1, 8, "test_none", &ret),
+		       "ffff8880deadbeef") == 0);
+	CU_TEST(ret == 0);
+
+	/* Failures */
+	btf_print(tep, &s, args, 2, 3, "test_func", &ret);
+	CU_TEST(ret == -1);
+	btf_print(tep, &s, args, 2, 8, NULL, &ret);
+	CU_TEST(ret == -1);
+	/* A type that is not a function is not found */
+	CU_TEST(strcmp(btf_print(tep, &s, args, 1, 8, "int", &ret),
+		       "ffff8880deadbeef") == 0);
+	CU_TEST(ret == 0);
+
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 static void test_btf_list_args(void)
 {
 	struct btf_blob blob = {
@@ -3673,6 +3752,7 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "trace_seq", test_trace_seq);
 	CU_add_test(suite, "debug printing", test_debug_print);
 	CU_add_test(suite, "BTF function prototypes", test_btf_list_args);
+	CU_add_test(suite, "BTF function arguments", test_btf_print_args);
 	CU_add_test(suite, "plugin directories", test_plugin_hook);
 	CU_add_test(suite, "plugin options", test_plugin_options);
 	CU_add_test(suite, "loading plugins", test_load_plugins);
-- 
2.53.0

