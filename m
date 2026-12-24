Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=LtbZXijMvBS3l1jSiv4lpM4Qbb7RpA/BMsfEOsmCOmw7M0ALA8+W72zxVsV/yYLjwziw
	 QrYxEalVBOfg+zfktUV7j3i78jcuVLUjMJGZXUeCgF5R09vuN7cHtOwVfXJEvd4zCQpWJ
	 Wk8F42RZDLaV/uEbLYQLRUutekrK2Os3Ja6gbFIii4r2kfm5fQaTOHRS3OJJ0lvchWzJt
	 uKGvDd4w1dNPL447wMWtg9Ak6cljUFIbqVVORo/QM7tuQ0KByQUy4nvRIMkHfE+sWq1h8
	 oWqFx1ISgcFn+GtY731BBn516Ih0589HTbtDwcI1OpK2h3MlZLJG9EPDqz5rdcpNfYQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=PVkio9wcfltpQvSBeNcv95vLZsPKGFsNj/MPCIAleB0=;
	b=TZHmgkxFqTsNcDCv02FuhS15NZ2vVmErIXeLgSLaEAn2kb3SeHYl+0K+K5SdgSsBYE9W
	 rgSj3TJGDe3gp4zzARLrhHEF5u3jtb7deJdpKUj/9UBBk22BG3QSUtH2pYV2/K/gTeOCl
	 +SL4vrIoWq1ca4Lx0ikQ1cpguWI3DxmldPkgE/WpU3tAWpfNkCBvt4eSDy6EkiZz7R2UD
	 6up4yUvRn8ysU6QEN3Kf5KiKXtkpfSoVmteBD2VkwXkkUiJDQQghVLae+QRC0h47DY+Ok
	 tlCS94K7GmXzJ9S5YbkmAAIDeKjNF0FcyiYUxtFeb1b/CUZuMWVLmpvbSwBoZKsV+oQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 8C684606A31A
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 7391C1F000DE;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqR-3MWr;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 05/85] libtraceevent utest: Add tests for the header page information
Date: Thu, 24 Dec 2026 16:29:57 -0500
Message-ID: <20261224213805.2312680-6-rostedt@goodmis.org>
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

Test tep_get_header_page_size(), tep_get_header_timestamp_size() and
tep_is_old_format(): they give the sizes of the commit and timestamp
fields of the captured header_page and of a 32 bit kernel's one, the
defaults when there is no header page (old format), and 0 or false for
a NULL handle.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 37 ++++++++++++++++++++++++++++++++++++
 1 file changed, 37 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 03ae3b8a986c..66cbd7c5b2c0 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -450,6 +450,42 @@ static void test_load_modules(void)
 	tep_free(tep);
 }
 
+static void test_header_page_info(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	/* Nothing loaded yet */
+	CU_TEST(tep_is_old_format(tep) == false);
+
+	/* The sizes of the commit and timestamp fields of the header page */
+	CU_TEST(tep_parse_header_page(tep, (char *)cap_header_page,
+				      strlen(cap_header_page),
+				      CAP_LONG_SIZE) == 0);
+	CU_TEST(tep_get_header_page_size(tep) == 8);
+	CU_TEST(tep_get_header_timestamp_size(tep) == 8);
+	CU_TEST(tep_is_old_format(tep) == false);
+
+	CU_TEST(tep_parse_header_page(tep, (char *)header_page_32,
+				      strlen(header_page_32), 4) == 0);
+	CU_TEST(tep_get_header_page_size(tep) == 4);
+	CU_TEST(tep_get_header_timestamp_size(tep) == 8);
+	CU_TEST(tep_is_old_format(tep) == false);
+
+	/* No header page: an old kernel */
+	tep_parse_header_page(tep, NULL, 0, 8);
+	CU_TEST(tep_get_header_page_size(tep) == 8);
+	CU_TEST(tep_get_header_timestamp_size(tep) == 8);
+	CU_TEST(tep_is_old_format(tep) == true);
+	tep_free(tep);
+
+	/* A NULL handle */
+	CU_TEST(tep_get_header_page_size(NULL) == 0);
+	CU_TEST(tep_get_header_timestamp_size(NULL) == 0);
+	CU_TEST(tep_is_old_format(NULL) == false);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -469,4 +505,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "parse printk_formats", test_parse_printk_formats);
 	CU_add_test(suite, "parse last_boot_info", test_parse_last_boot_info);
 	CU_add_test(suite, "load modules", test_load_modules);
+	CU_add_test(suite, "header page information", test_header_page_info);
 }
-- 
2.53.0

