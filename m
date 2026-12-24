Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=38LGTPcudusRjGW8jSXAbvSkSTeEXiDGfEPDz8l7HTTr7/z7RVTdfKH1NLuguuRu+TAb
	 MgdCqNsg+Su2sZVPUzXlRjgd9Qwvmnh/cChvdHnzPvSuLXH+yrQ97Er+BV4aNeX0euudo
	 IlMp6/f/coevLfpxef0bUrhFHTRV72KEVl2youogzljojgz16PqZ/fnD32RAjtgeKE8Zp
	 T5YQGMTr1eAqqAPP3aTwrQJtM7JiXPaw8RqHp4xjUXMNBTiLbTZOVa15tAYTMa8EGlajt
	 oYwWiu1mzRU9yV9nvsbVDoxsUBqV1pI8k7sKH1Z92EbZvOBClegaPqD/igwe1StmWdQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=MkTNB8K2nMfmOjpj5jVwaGjxIj9qbQUPD0gOS2jrej8=;
	b=N+VWmq+wppNaxGYaGIADq1AcwsAr9ufY2lVlgo1n5NoUOCZULkCsE2qftO6wKuCzjpFC
	 8IovCLg/4/qdgyKmkaSr3GlRvdSoafg0+FZuFIEltWR/SDAe8C3Glfq/ZeLTBM22woK5Q
	 L9v8+NvYb3Y3fxcwrJ5fSXP4DoFlo20CYdcVu5w6N8cjj8n8CbBDNUlPTy+ZA0VdW9If1
	 WAMEl31YopWUDxUc8vV/kjRAPAdT6i2XtRfVpdtZayFLrRc/6Kv5sNi6xLeWAufOCQrF+
	 w0fADX6QEL8xfOGVCKeFL/ga3f+qKj7lYmrmHXmcIpXN7AjOcNAi0Pv1Nw6HwAFT3MQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 4154B606A690
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 29CB71F000E8;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hs4-2DgJ;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 30/85] libtraceevent utest: Add tests for finding functions
Date: Thu, 24 Dec 2026 16:30:22 -0500
Message-ID: <20261224213805.2312680-31-rostedt@goodmis.org>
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

Test tep_find_function(), tep_find_function_address() and
tep_find_function_info() with the captured kallsyms: an address finds
the function it is in (at its start, inside, at its last byte, the
last function at its start, "t" symbols too), its start address, and
its size up to the next symbol, while addresses before the first
symbol, or in a handle without functions, are not found.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 66 ++++++++++++++++++++++++++++++++++++
 1 file changed, 66 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index fad098b7d2da..e4f2a08fc4fb 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1632,6 +1632,71 @@ static void test_commands(void)
 	tep_free(tep);
 }
 
+static void test_func_find(void)
+{
+	unsigned long long start;
+	struct tep_handle *tep;
+	unsigned long size;
+	const char *name;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* entry_SYSCALL_64 is at _text + 0x80, the next symbol at + 0xab */
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x80),
+		       "entry_SYSCALL_64") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x85),
+		       "entry_SYSCALL_64") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0xaa),
+		       "entry_SYSCALL_64") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0xab),
+		       "entry_SYSCALL_64_safe_stack") == 0);
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x7f),
+		       "x86_verw_sel") == 0);
+	/* "t" symbols are functions too */
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x140),
+		       "syscall_return_via_sysret") == 0);
+	/* The last symbol, at _text + 0x1550 */
+	CU_TEST(strcmp(tep_find_function(tep, CAP_TEXT + 0x1550),
+		       "asm_sysvec_deferred_error") == 0);
+	/* Before the first symbol */
+	CU_TEST(tep_find_function(tep, CAP_TEXT - 1) == NULL);
+
+	CU_TEST(tep_find_function_address(tep, CAP_TEXT + 0x85) ==
+		CAP_TEXT + 0x80);
+	CU_TEST(tep_find_function_address(tep, CAP_TEXT + 0x1031) ==
+		CAP_TEXT + 0x1030);
+	CU_TEST(tep_find_function_address(tep, CAP_TEXT - 1) == 0);
+
+	name = NULL;
+	start = size = 0;
+	CU_TEST(tep_find_function_info(tep, CAP_TEXT + 0x85, &name, &start,
+				       &size) == 1);
+	CU_TEST(name && strcmp(name, "entry_SYSCALL_64") == 0);
+	CU_TEST(start == CAP_TEXT + 0x80);
+	CU_TEST(size == 0x2b);
+	CU_TEST(tep_find_function_info(tep, CAP_TEXT + 0x1030, &name, &start,
+				       &size) == 1);
+	CU_TEST(name && strcmp(name, "asm_exc_divide_error") == 0);
+	CU_TEST(start == CAP_TEXT + 0x1030);
+	CU_TEST(size == 0x20);
+	/* Any of the outputs may be NULL */
+	CU_TEST(tep_find_function_info(tep, CAP_TEXT + 0x85, NULL, NULL,
+				       NULL) == 1);
+	CU_TEST(tep_find_function_info(tep, CAP_TEXT - 1, &name, &start,
+				       &size) == 0);
+	tep_free(tep);
+
+	/* No functions */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_find_function(tep, CAP_TEXT) == NULL);
+	CU_TEST(tep_find_function_address(tep, CAP_TEXT) == 0);
+	CU_TEST(tep_find_function_info(tep, CAP_TEXT, &name, &start,
+				       &size) == 0);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1673,4 +1738,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "print fields", test_field_print);
 	CU_add_test(suite, "parse record common fields", test_record_parse);
 	CU_add_test(suite, "pid to comm mappings", test_commands);
+	CU_add_test(suite, "find functions", test_func_find);
 }
-- 
2.53.0

