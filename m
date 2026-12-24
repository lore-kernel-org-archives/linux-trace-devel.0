Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=4sO4brwDrBb1zrfePIV/WLUn2E0wOiaoMHlaP2tSCOxSLj2B1ZmnkACRLpRwMMrrhJbI
	 gfV42gKioXu+RZlfPURY1Higo8WheQtUu+auyPCvzR77vTa7QEi1yIODh+uBhvCvWQPSv
	 EE0c0vZpiz2ScXe0dA84Zb+xxlWqhWCDiXbrHsRAuTYpUtq2Zs76som6CU1uoEXLQlTFv
	 XeVbTtKjzoMjsrfW2U4ejeo+5yqeSKg0s26hq/JnK/CO2i7Va7C/vz9cB1isnnAw1DkzA
	 S3B4XW/++n5k/AniP3eU193RtAjwTSkmzu1d9NbHwgHZFIHZfIrZBuASx1aPwQOgxhg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=rSAPZGVYOjKIJtnEBpSUwV1xxu/H7ZHZ4lNGjzwdXYY=;
	b=2w/pPS+YJrPiFco1YIDymZIQS9bW+VXQMn99mrfYMrCgIAl+6/Q4qdKLoozjWrN2rM9a
	 /D1m5tgURSHm1TcGfCFSFCm6ETp+Agbryr4/TwIqnpDQB2wIC5dexi8ozh2hB+RtuzjEs
	 2p+D0momfhSAk+fjqQH65E1xzFvGKebrATSLCWtUeJ5So805uL8TqkOTc6x26bcVmBpnu
	 sJuCdzPZWuB9gR2G6bXWq8gmoaOJiqUyS2CaU6MXF7nDQCp+NMZeAGHGVm3iNyobhkO31
	 g9a0ntxwi7NOe/fD3WbiO3A/Rrm3t657k86T+WxF/PXxWeo0+xGui8JJnHagH3CU0pg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C5826606A31A
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 879A01F000E8;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqd-3lis;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 08/85] libtraceevent utest: Add tests for tep_get_cpus() and tep_set_cpus()
Date: Thu, 24 Dec 2026 16:30:00 -0500
Message-ID: <20261224213805.2312680-9-rostedt@goodmis.org>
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

Test that the number of CPUs is 0 on a new handle and is what
tep_set_cpus() set after, and that a NULL handle gives 0 and is
ignored by tep_set_cpus().

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 19 +++++++++++++++++++
 1 file changed, 19 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 9f79afb541b6..d7fc177aa547 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -537,6 +537,24 @@ static void test_long_size(void)
 	CU_TEST(tep_get_long_size(NULL) == 0);
 }
 
+static void test_cpus(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_get_cpus(tep) == 0);
+	tep_set_cpus(tep, 1);
+	CU_TEST(tep_get_cpus(tep) == 1);
+	tep_set_cpus(tep, 256);
+	CU_TEST(tep_get_cpus(tep) == 256);
+	tep_free(tep);
+
+	CU_TEST(tep_get_cpus(NULL) == 0);
+	/* Must not crash */
+	tep_set_cpus(NULL, 4);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -559,4 +577,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "header page information", test_header_page_info);
 	CU_add_test(suite, "page and sub-buffer sizes", test_page_size);
 	CU_add_test(suite, "long size", test_long_size);
+	CU_add_test(suite, "number of CPUs", test_cpus);
 }
-- 
2.53.0

