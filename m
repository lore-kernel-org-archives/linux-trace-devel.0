Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=oIPcNyUEOWmNSC7M+0Ona1ktHiR3tH0fcHGkIrXZjMjoxGd5lUj+TpZ3ktMky76LcNo4
	 vgKKzDiyaDTBttjPMfOV8WiXEuQJaOJnkb2g0dFjeBFVUWAGkjau0VhuTtawRJXcGoSXh
	 VbwsGSnDXPb4wQFg6NjQYMzxJL4741pGYmgIuYMXpPPre74Ul4Drz1DefL9CYM4olS+7D
	 vSqzdIKKPjTj2Iau2k4ITuD8p9eTYcBhNWzC5ZfOZilHaHSUswLAiwgXPU9juQ1bAJS0h
	 Ja4xod4/kCPyBndGoig6gWziUZoE1xPEV9sHZ6NBdkyOCHxCUoMCoMK9abDADbBlJfw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=PGLfUsgEgj6FTi91MkeidnA9irgLhLvQWmKlNVhNdbQ=;
	b=AML89wNvxoTqho+IE2h0Am1t2Hf9ZlgTfY0ECW3vMwR2HIBIglxI6JmW0UswfycDIGCC
	 HHXZhv8xgXPOmdRGjIF9gacHB5P3i/oGo4dz8LH3FTGufdbv/QcYXObK/vlWksAYCdZIT
	 wqa1VfRnA/tNqn9EkK1heZFu5jS1RaKXNmQSaXB9VSyxo/kZcdRwrlQAuYreWBxPxbc7p
	 7MXCcyBaAfGHwsFY46kKzw0ENgR6lp/qLuQUIKMbbe8p1ZsXKcgl/sNFgTF223OKZuqjy
	 X6yp2gwhbqwoE8D++MPea2Uti/JfNgIWxGD0X/RkFczl6Eyfvrey2IicnRmXJV8Ne8w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id CE50E606A334
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 998411F008B4;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqh-3sqz;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 09/85] libtraceevent utest: Add tests for the handle flags
Date: Thu, 24 Dec 2026 16:30:01 -0500
Message-ID: <20261224213805.2312680-10-rostedt@goodmis.org>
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

Test tep_set_flag(), tep_clear_flag() and tep_test_flag(): no flag is
set on a new handle, setting or clearing one flag does not change the
others, and a NULL handle has no flags set.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 37 ++++++++++++++++++++++++++++++++++++
 1 file changed, 37 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index d7fc177aa547..ae7ca1ed95ac 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -555,6 +555,42 @@ static void test_cpus(void)
 	tep_set_cpus(NULL, 4);
 }
 
+static void test_flags(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	CU_TEST(!tep_test_flag(tep, TEP_NSEC_OUTPUT));
+	CU_TEST(!tep_test_flag(tep, TEP_DISABLE_SYS_PLUGINS));
+	CU_TEST(!tep_test_flag(tep, TEP_DISABLE_PLUGINS));
+
+	tep_set_flag(tep, TEP_NSEC_OUTPUT);
+	CU_TEST(tep_test_flag(tep, TEP_NSEC_OUTPUT));
+	CU_TEST(!tep_test_flag(tep, TEP_DISABLE_SYS_PLUGINS));
+	CU_TEST(!tep_test_flag(tep, TEP_DISABLE_PLUGINS));
+
+	tep_set_flag(tep, TEP_DISABLE_PLUGINS);
+	CU_TEST(tep_test_flag(tep, TEP_NSEC_OUTPUT));
+	CU_TEST(tep_test_flag(tep, TEP_DISABLE_PLUGINS));
+
+	/* Clearing one flag leaves the others alone */
+	tep_clear_flag(tep, TEP_NSEC_OUTPUT);
+	CU_TEST(!tep_test_flag(tep, TEP_NSEC_OUTPUT));
+	CU_TEST(tep_test_flag(tep, TEP_DISABLE_PLUGINS));
+	CU_TEST(!tep_test_flag(tep, TEP_DISABLE_SYS_PLUGINS));
+
+	/* Clearing a flag that is not set does nothing */
+	tep_clear_flag(tep, TEP_DISABLE_SYS_PLUGINS);
+	CU_TEST(tep_test_flag(tep, TEP_DISABLE_PLUGINS));
+	tep_clear_flag(tep, TEP_DISABLE_PLUGINS);
+	CU_TEST(!tep_test_flag(tep, TEP_DISABLE_PLUGINS));
+	tep_free(tep);
+
+	CU_TEST(!tep_test_flag(NULL, TEP_NSEC_OUTPUT));
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -578,4 +614,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "page and sub-buffer sizes", test_page_size);
 	CU_add_test(suite, "long size", test_long_size);
 	CU_add_test(suite, "number of CPUs", test_cpus);
+	CU_add_test(suite, "handle flags", test_flags);
 }
-- 
2.53.0

