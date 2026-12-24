Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=lo01QuoPMBYyoxRXSZvYRYvL9wJc/WhkXQ7+4s1sVM8ihCaTcitFRcNaAyUJrIcADEX/
	 Gd+f5z0NnLufmmswxwB1jpnpUDFBbGlfZrcNRU2CRKpAQW+2Zpxv50ryyBNPxN8JO2bx2
	 Twogj1rc3RU33+wTEQ4pAd19Mt82Vgqf6wmGi5Ujvv0FHTJC6aAfhCDTOOC2N/JsCNzGv
	 A0Xxmp/HKeSezLBhcTVhJ6yu9RzIXK743vzhlTfVchPMZTa7UddK1buD/HIckThn/v8HL
	 /iP/YpvUcBRM+JI1FAQV/zef+QiQSGCLkuS1zkhaud4wNb+b0AcQ8WBVYrgVwkLdmDw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=/Avzd9w6QnnYUI5u2WMusSE9EhS2NhOGUrwU+MEb3uo=;
	b=lGI1/b3pAxVo3hwnO0nU5ayUtqxqiZcHjFeUcJAqjRCt/PKnTlzMKLyiXRKxLl7lBtSh
	 xBwyfrzH04I2S0kO9WA5pNSNVdlyYEV1FMWqUN2a6yYRpxLJ7aiTl7RVvorOf/7nEViiF
	 rFjqR8y40jXu0wUi8Sh44SNcgG6qPQvTsWjZvYResVCpWB0mw+fT1ofuoIltIgng+k02C
	 N2czJ8pBX4kRr3eqe7XJTmgyf5MXB3A0QCu/JP1HSrnB0NvGhB9PDPIvmPA4azXSD8Gno
	 Pv8RY8oC/jyM+5Jsi9da6bBqF5vYheKFwwQLlEyD1idkkJjuH0FrLaPjoAN/q/6U+Rg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B1A53606A6A1
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id A40591F000E8;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009htS-482S;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 47/85] libtraceevent utest: Add tests for tep_btf_list_args()
Date: Thu, 24 Dec 2026 16:30:39 -0500
Message-ID: <20261224213805.2312680-48-rostedt@goodmis.org>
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

Test tep_btf_list_args() with a small BTF blob built by the test (so
the result does not depend on the running kernel), holding
"int test_func(const char *name, int count)" and
"void test_void(void)": it fails without BTF loaded and for names that
are not functions in it, and otherwise returns the number of arguments
and writes their types and names, also for a compiler made copy of a
function (test_func.isra.0).

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 96 ++++++++++++++++++++++++++++++++++++
 1 file changed, 96 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index f466cd1319da..0ca8b664ad2c 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -5,6 +5,7 @@
  * traceevent-capture.c).
  */
 #include <errno.h>
+#include <stddef.h>
 #include <stdint.h>
 #include <stdio.h>
 #include <stdlib.h>
@@ -2896,6 +2897,100 @@ static void test_debug_print(void)
 	trace_seq_destroy(&s);
 }
 
+/*
+ * A small BTF blob (in host byte order, as BTF is) with:
+ *   int test_func(const char *name, int count);
+ *   void test_void(void);
+ */
+static const char btf_strings[] =
+	"\0int\0char\0name\0count\0test_func\0test_void";
+
+#define BTF_INFO(kind, vlen)	(((kind) << 24) | (vlen))
+
+static const unsigned int btf_types[] = {
+	/* [1] int: name, info (INT), size, encoding (signed) | bits */
+	1, BTF_INFO(1, 0), 4, (1 << 24) | 32,
+	/* [2] char */
+	5, BTF_INFO(1, 0), 1, (1 << 24) | 8,
+	/* [3] const char */
+	0, BTF_INFO(10, 0), 2,
+	/* [4] const char * */
+	0, BTF_INFO(2, 0), 3,
+	/* [5] int (const char *name, int count) */
+	0, BTF_INFO(13, 2), 1, 10, 4, 15, 1,
+	/* [6] test_func, global */
+	21, BTF_INFO(12, 1), 5,
+	/* [7] void (void) */
+	0, BTF_INFO(13, 0), 0,
+	/* [8] test_void */
+	31, BTF_INFO(12, 1), 7,
+};
+
+struct btf_blob {
+	unsigned short	magic;
+	unsigned char	version;
+	unsigned char	flags;
+	unsigned int	hdr_len;
+	unsigned int	type_off;
+	unsigned int	type_len;
+	unsigned int	str_off;
+	unsigned int	str_len;
+	unsigned int	types[ARRAY_SIZE(btf_types)];
+	char		strings[sizeof(btf_strings)];
+};
+
+static void test_btf_list_args(void)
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
+	struct tep_handle *tep;
+	struct trace_seq s;
+
+	memcpy(blob.types, btf_types, sizeof(btf_types));
+	memcpy(blob.strings, btf_strings, sizeof(btf_strings));
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* No BTF loaded */
+	CU_TEST(tep_btf_list_args(tep, &s, "test_func") < 0);
+
+	CU_TEST_FATAL(tep_load_btf(tep, &blob, sizeof(blob)) == 0);
+
+	/* Returns the number of arguments, and lists them */
+	trace_seq_reset(&s);
+	CU_TEST(tep_btf_list_args(tep, &s, "test_func") == 2);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "const char *name, int count") == 0);
+
+	/* A compiler made copy of the function */
+	trace_seq_reset(&s);
+	CU_TEST(tep_btf_list_args(tep, &s, "test_func.isra.0") == 2);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "const char *name, int count") == 0);
+
+	/* No arguments */
+	trace_seq_reset(&s);
+	CU_TEST(tep_btf_list_args(tep, &s, "test_void") == 0);
+	trace_seq_terminate(&s);
+	CU_TEST(strcmp(s.buffer, "") == 0);
+
+	/* Functions that are not there, or not functions */
+	CU_TEST(tep_btf_list_args(tep, &s, "test_none") < 0);
+	CU_TEST(tep_btf_list_args(tep, &s, "int") < 0);
+
+	tep_free(tep);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2949,4 +3044,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "kbuffer timestamps", test_kbuffer_timestamp);
 	CU_add_test(suite, "trace_seq", test_trace_seq);
 	CU_add_test(suite, "debug printing", test_debug_print);
+	CU_add_test(suite, "BTF function prototypes", test_btf_list_args);
 }
-- 
2.53.0

