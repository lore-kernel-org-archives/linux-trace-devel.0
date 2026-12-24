Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=Lh1sTC6LHGwVC7LQojir6i1P6omGc6cpNyW1jTKu0vdTBnmjQzjo7Sry4xHkIO2EMngX
	 lcQ0TxH8tD6ZVKx6x9y1Dr977OMg4oTYifBxuzNQjKAwnjSwa1I+Hjj7hs4wPLLClPVWz
	 GpkqFgbsJSAbRtnXPMPsOk5hTVyDI2ltROSOam5zGDTYBOLFJa6EhQXsQQ1B4/6jPVJtW
	 /8XWdgLpr7ihyWsaxO4IhUb5da1hnz75A+v58p1l8Iuk9D269TGmgi+wAHKAy59nwNOD2
	 1XtODsQsMIE87JoEu4UFY8UfnSfQOYq1A+b3pJX46NlR4eLdyGy6vGVYoMz56BfLJOQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=I44O8IXYQuFxHuTZzQcsKpQ3hmNJWfda6d6RBWSfJ7g=;
	b=xhBY4r/RQWFtRRRvrCBs/ziLhcwWozaWsGiU3Yl5iGCJDDr6imWYbqsvtNdOwmFfbE3L
	 55FYtehaSChpF+rrA6F4BcyGOBAjCSsX1M97wGB0RGk8kBtISuDmiK/WRiNlvtTs1MvXF
	 sGkZXkRmslOfN5BukyVad266VcBTkq/oU4U2Ua46J1ivqudsOWWc4s++cL7JncMmHgWcO
	 P2uZU3dtbAR1mVBm4Tj1ykFVOZ3JYyHoyb+Vhc9bqGCS1U2tr4PuNTvGFX+hoP1IE/FzY
	 VuqdkMcl/hnP8ZQMfYfoCMSxLbbbTFIj/SjBVEir9Dt6dxURoS+dwdXvcWvM8tZVFUg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id E6DAA606A33C
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id C0B801F00AE7;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hr1-0LXQ;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 14/85] libtraceevent utest: Add tests for tep_strerror()
Date: Thu, 24 Dec 2026 16:30:06 -0500
Message-ID: <20261224213805.2312680-15-rostedt@goodmis.org>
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

Test that tep_strerror() gives the strings of library errors and of
regular errno values, cuts them to the size of the buffer, and returns
-1 for numbers outside the library's error range, leaving the buffer
alone.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 38 ++++++++++++++++++++++++++++++++++++
 1 file changed, 38 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 86081f86c1e9..555c66a470dd 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -4,6 +4,7 @@
  * mostly run against trace data captured from a real kernel (see
  * traceevent-capture.c).
  */
+#include <errno.h>
 #include <stdio.h>
 #include <stdlib.h>
 #include <string.h>
@@ -792,6 +793,42 @@ static void test_read_number(void)
 	tep_free(tep);
 }
 
+static void test_strerror(void)
+{
+	struct tep_handle *tep;
+	char buf[128];
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* Library errors */
+	CU_TEST(tep_strerror(tep, TEP_ERRNO__READ_ID_FAILED, buf,
+			     sizeof(buf)) == 0);
+	CU_TEST(strcmp(buf, "failed to read event id") == 0);
+	CU_TEST(tep_strerror(tep, TEP_ERRNO__FILTER_MISS, buf,
+			     sizeof(buf)) == 0);
+	CU_TEST(strcmp(buf, "record does not match to filter") == 0);
+
+	/* The string is cut to fit the buffer */
+	CU_TEST(tep_strerror(tep, TEP_ERRNO__READ_ID_FAILED, buf, 7) == 0);
+	CU_TEST(strcmp(buf, "failed") == 0);
+
+	/* Regular errno values */
+	CU_TEST(tep_strerror(tep, EINVAL, buf, sizeof(buf)) == 0);
+	CU_TEST(strcmp(buf, strerror(EINVAL)) == 0);
+	CU_TEST(tep_strerror(tep, ENOMEM, buf, sizeof(buf)) == 0);
+	CU_TEST(strcmp(buf, strerror(ENOMEM)) == 0);
+
+	/* Invalid error numbers leave the buffer alone */
+	strcpy(buf, "unchanged");
+	CU_TEST(tep_strerror(tep, __TEP_ERRNO__START, buf, sizeof(buf)) == -1);
+	CU_TEST(tep_strerror(tep, __TEP_ERRNO__END, buf, sizeof(buf)) == -1);
+	CU_TEST(tep_strerror(tep, __TEP_ERRNO__START - 1, buf,
+			     sizeof(buf)) == -1);
+	CU_TEST(strcmp(buf, "unchanged") == 0);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -821,4 +858,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "file endianness", test_file_endian);
 	CU_add_test(suite, "host endianness", test_host_endian);
 	CU_add_test(suite, "read numbers", test_read_number);
+	CU_add_test(suite, "error strings", test_strerror);
 }
-- 
2.53.0

