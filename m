Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=SLaLpbZSqamcC8fnPK3+cUJFoP6L8Eh1tMj+8FUJGVxQkpuTB5Jk/dsN+wonwDWn1mST
	 fDvtdnFtjldaADR9cbJjEg/aSxMXQ9moZDrchDhU8xsDrdbG8bG8E+mfBuJ3H8rKzx/+f
	 bpqW0zDKfUeDMb+vFeuUnQxVezRyJWW9q9mSTq3MB6Aqf4MuL/a41J7dGf8/ihXGp+ZcF
	 lqqdI9yowZR8U4TsRviI7F5DmHzUH7tNYD+VSIWbeNK7hTswfiIhCcUm2hQEBC5a76T73
	 nqGr1yuHtIQa9UplRS6EDxzz0ah+4gy1zq69s/BYKO4T0vHYZrx/8tC8yM5eikCEBpw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=wK50v9/Ewi1TbcgpAn4CvLwLoP1OJKL3fVUt9WPFjto=;
	b=eeFy2N2MDCcfnK8HmTPv7hIO2yNU/kQnMpDRVLIndsyIA+aTfD3SV6lZV2uzeonXe2fD
	 MjpLaUXrEboAGZKsVaXJY5xD9Xjg+lUOvqUhvkVoAdyLuYR8P5jtqF2IFyFTgI/Y/yGYZ
	 a1bAPsXlzn352iks/cQDHXdU/Td+wmyMBHuGi2ErVTWqwA54rJtVuFjT5I9FqWauZ/rlA
	 ton/+Y9jmp9MTx9/jfBLAS2wroLIxjpGg7HaB3pA9AHyCCbOzjmZ2bACQXNlTmRaTi19y
	 W+TYnLE/Mnd7rXkk/bfakh9KQ5S1xoLQhQrV7AchloMHFeQfxecVZi0DMXzA/7WdvLQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2AE3D606A68B
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id A83D21F00AC4;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hqt-06m5;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 12/85] libtraceevent utest: Add tests for the host endianness
Date: Thu, 24 Dec 2026 16:30:04 -0500
Message-ID: <20261224213805.2312680-13-rostedt@goodmis.org>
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

Test that tep_is_bigendian() and tep_is_local_bigendian() of a new
handle match the byte order the test was built for, that
tep_set_local_bigendian() changes what tep_is_local_bigendian() returns,
and that it is used to read the data: setting the opposite of the
file's byte order makes tep_read_number() swap the bytes.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 34 ++++++++++++++++++++++++++++++++++
 1 file changed, 34 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index bf71d786ad05..0ce9b343d5fc 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -723,6 +723,39 @@ static void test_file_endian(void)
 	trace_seq_destroy(&s);
 }
 
+static void test_host_endian(void)
+{
+	static const unsigned char raw[2] = { 0x12, 0x34 };
+	struct tep_handle *tep;
+	bool big = __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__;
+	unsigned short native;
+
+	memcpy(&native, raw, 2);
+
+	CU_TEST(!!tep_is_bigendian() == big);
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_is_local_bigendian(tep) == big);
+
+	/* Data in the host's byte order is read as is */
+	tep_set_file_bigendian(tep, big ? TEP_BIG_ENDIAN : TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_read_number(tep, raw, 2) == native);
+
+	/* Claiming the other byte order for the host makes it swap */
+	tep_set_local_bigendian(tep, big ? TEP_LITTLE_ENDIAN : TEP_BIG_ENDIAN);
+	CU_TEST(tep_is_local_bigendian(tep) == !big);
+	CU_TEST(tep_read_number(tep, raw, 2) ==
+		(unsigned short)(native << 8 | native >> 8));
+
+	tep_set_local_bigendian(tep, big ? TEP_BIG_ENDIAN : TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_is_local_bigendian(tep) == big);
+	CU_TEST(tep_read_number(tep, raw, 2) == native);
+	tep_free(tep);
+
+	CU_TEST(tep_is_local_bigendian(NULL) == false);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -750,4 +783,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "handle references", test_handle_ref);
 	CU_add_test(suite, "kbuffer of a handle", test_tep_kbuffer);
 	CU_add_test(suite, "file endianness", test_file_endian);
+	CU_add_test(suite, "host endianness", test_host_endian);
 }
-- 
2.53.0

