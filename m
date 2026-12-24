Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=ArNLi5YGY9zDigwSdbJ9Jqhcgt48UHNsgpD4IU4clX7QJ39uQuGi1UwbLn7L+iFmgR7k
	 sR38vvjdmllpAonL25n+Wq0gaNbGwDFs0cyCP+MZsh3HCOSMLguHyCh6VT9g7BnNxQlVb
	 H2ZQaqAvrUQNUhvOjK5qgCvXbmq6Ef/X3uy+u+DxBw/cDI/LWIIyAtKh2d8MlptB37CfP
	 MzjyMMxhM9VVP/XjsBo1Z7hxN/DqyzHMoIkmQw5e0PRX+Y7d94L4P1bUY5KqndtiuAoBm
	 MmsoO7IDgEDAJ3qQrtvo95ZhUTb9/eZLJlNG7yE+6AxdhlAbxSr9KMvO7ikHNUTu+lg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=ygTaI7BixJaFaJ4P4dbJyfEOL3/hwmDTtI54yNz4O4k=;
	b=W3BOHb3gzfHXkkDXOLq17fVnhc8eB+sDzSwsdYwDiW44TVBNvX33pUVTElPfD7IqB3u6
	 39Lbb+SmUyEDKjMYeTBnyXs60qlM/cSTUdl3SF8h7+jHpp838N++QP9alQC/AwFBOIbN0
	 nOU+xZpKFthl8t1/nXhsFevMqG42Drar/Tsc2+E1ISU6f6AvVOsJNhbwwguOQgIjXgzHG
	 0TDDhGzp2e3sgZfR1hhsF/RMU+YRHsyhRwsHf3rKEFGGCGZanOiV1Nc6qV8sGlBPGyaUy
	 AzME9KmVliYSsPA3YmNDieVhZBUhWjsW8ktKND8nZ1j1XctkYC78xH64PjUJ30ayTTg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C6725606A32A
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 787EA1F000E7;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqV-3UDg;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 06/85] libtraceevent utest: Add tests for the page and sub-buffer sizes
Date: Thu, 24 Dec 2026 16:29:58 -0500
Message-ID: <20261224213805.2312680-7-rostedt@goodmis.org>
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

Test tep_set_page_size(), tep_get_page_size(), tep_get_sub_buffer_size(),
tep_get_sub_buffer_data_size() and tep_get_sub_buffer_commit_offset():
the page size is what was set, the sub-buffer size, data size and
commit offset come from the captured header_page, and the commit of
the captured sub-buffer is found at that offset. A NULL handle gives 0
for the page size and -1 for the others.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 36 ++++++++++++++++++++++++++++++++++++
 1 file changed, 36 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 66cbd7c5b2c0..29be6b13c144 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -486,6 +486,41 @@ static void test_header_page_info(void)
 	CU_TEST(tep_is_old_format(NULL) == false);
 }
 
+static void test_page_size(void)
+{
+	struct tep_handle *tep;
+	int offset;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	CU_TEST(tep_get_page_size(tep) == 0);
+	tep_set_page_size(tep, 4096);
+	CU_TEST(tep_get_page_size(tep) == 4096);
+	tep_set_page_size(tep, 65536);
+	CU_TEST(tep_get_page_size(tep) == 65536);
+
+	CU_TEST(tep_parse_header_page(tep, (char *)cap_header_page,
+				      strlen(cap_header_page),
+				      CAP_LONG_SIZE) == 0);
+	/* The sub-buffer layout comes from the header page, not the page size */
+	CU_TEST(tep_get_sub_buffer_size(tep) == CAP_SUBBUF_SIZE);
+	CU_TEST(tep_get_sub_buffer_data_size(tep) == CAP_SUBBUF_SIZE - 16);
+	offset = tep_get_sub_buffer_commit_offset(tep);
+	CU_TEST(offset == 8);
+	/* The commit of the captured sub-buffer is found at that offset */
+	CU_TEST((cap_le32(cap_subbuf + offset) & ((1 << 27) - 1)) ==
+		CAP_SUBBUF_COMMIT);
+	CU_TEST(CAP_SUBBUF_COMMIT <= tep_get_sub_buffer_data_size(tep));
+	CU_TEST(tep_get_page_size(tep) == 65536);
+	tep_free(tep);
+
+	CU_TEST(tep_get_page_size(NULL) == 0);
+	CU_TEST(tep_get_sub_buffer_size(NULL) == -1);
+	CU_TEST(tep_get_sub_buffer_data_size(NULL) == -1);
+	CU_TEST(tep_get_sub_buffer_commit_offset(NULL) == -1);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -506,4 +541,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "parse last_boot_info", test_parse_last_boot_info);
 	CU_add_test(suite, "load modules", test_load_modules);
 	CU_add_test(suite, "header page information", test_header_page_info);
+	CU_add_test(suite, "page and sub-buffer sizes", test_page_size);
 }
-- 
2.53.0

