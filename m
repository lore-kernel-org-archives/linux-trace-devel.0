Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=T2OoUrnl1RYF/Qr1pHqToP2JqgSoQwiEA51IBwWh99kVzEAu94DbavnltpaTgTaKzNPe
	 LFCpIGxJYgwc63WgIkObD4Ns04F2ibzovHY0aKMgPvtNxeGT64dg3ZcCHRhX1WA80m3rm
	 vs1M+8OAWdOCuzwLFjJ0lVUqZtVXumTjAUO4xTC1DlLGJKEUnI5GKvc5L6TGLh5q79NuS
	 zg8AbDNumAcgJEldV/wrvkaQd5+HXYh1iHp0pNXn7/XIoJu8LfdccUNkJbuxtbg9Xh4qw
	 6+IfG+CZP2fgCMH4bVYgk450W4+aZSW3qwKWRPo62w8nUyJESM6MjXF+2+j/wVrfaCw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=+t88p+OFWaRPVCV/XH74ba4aKhaDV7SyzylxsIfRDrk=;
	b=Ft6bis5MiiVtiwJJdQHY6ECd9VMdRhNRmkZbVVSItOkwaHLV22timI1BAh7pV6YPOjKY
	 T2dsw3J9//794tHFCQlko6ziiP6xF9U+f5oikDJ5vVPhCM20upDy9rnSI1WT9RAwXGkIF
	 /zE3RhG+jbh75EOopgEiBq6XUTTZ1b7hNfEN2RdlRLRD1rOSkMrBgVNDZBu+f6Ho4Av64
	 d9fSn1Ae42CbVR8ou94akHs/NUC5gZ55IhD8Ry1SB/TlpL9cxYDwIC+YzQYKsiT2wzbVM
	 h1p2TZR6GgD6d07bjRx+XtnOTdRwORKnbfC/QaIz1uMH/6mFghh7uNd1nCgP8+9OqJA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2AD9E606A686
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id AFB791F00ACA;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hqx-0EFY;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 13/85] libtraceevent utest: Add tests for tep_read_number()
Date: Thu, 24 Dec 2026 16:30:05 -0500
Message-ID: <20261224213805.2312680-14-rostedt@goodmis.org>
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

Test that tep_read_number() reads 1, 2, 4 and 8 byte numbers, aligned
or not, from little and big endian data, returns 0 for other sizes,
and reads the timestamp of the captured sub-buffer.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 37 ++++++++++++++++++++++++++++++++++++
 1 file changed, 37 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 0ce9b343d5fc..86081f86c1e9 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -756,6 +756,42 @@ static void test_host_endian(void)
 	CU_TEST(tep_is_local_bigendian(NULL) == false);
 }
 
+static void test_read_number(void)
+{
+	static const unsigned char raw[8] = {
+		0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08
+	};
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_read_number(tep, raw, 1) == 0x01);
+	CU_TEST(tep_read_number(tep, raw, 2) == 0x0201);
+	CU_TEST(tep_read_number(tep, raw, 4) == 0x04030201);
+	CU_TEST(tep_read_number(tep, raw, 8) == 0x0807060504030201ULL);
+	/* Unaligned */
+	CU_TEST(tep_read_number(tep, raw + 1, 4) == 0x05040302);
+
+	tep_set_file_bigendian(tep, TEP_BIG_ENDIAN);
+	CU_TEST(tep_read_number(tep, raw, 1) == 0x01);
+	CU_TEST(tep_read_number(tep, raw, 2) == 0x0102);
+	CU_TEST(tep_read_number(tep, raw, 4) == 0x01020304);
+	CU_TEST(tep_read_number(tep, raw, 8) == 0x0102030405060708ULL);
+
+	/* Invalid sizes */
+	CU_TEST(tep_read_number(tep, raw, 3) == 0);
+	CU_TEST(tep_read_number(tep, raw, 0) == 0);
+	tep_free(tep);
+
+	/* The timestamp of the captured sub-buffer */
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_read_number(tep, cap_subbuf, 8) == CAP_SUBBUF_TS);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -784,4 +820,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "kbuffer of a handle", test_tep_kbuffer);
 	CU_add_test(suite, "file endianness", test_file_endian);
 	CU_add_test(suite, "host endianness", test_host_endian);
+	CU_add_test(suite, "read numbers", test_read_number);
 }
-- 
2.53.0

