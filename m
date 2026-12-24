Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=UKiCAe97Y8D45JoOrdq7SdTL0kXinmiT7OmRJnwaVPd1Qa0NuVsD/omtLby1WmLV2Z9x
	 UTlMqnMkVUuZ0kMZuUsSIQ0U2fsVInVJd23SsY2N9EhvAzuScXZJfInUiIZWI5T6sVzPK
	 qOUq8e3LWU3vfonYUzuZEZLGeAGuaY3ypGy1mV6wk9I6lD6vhNZvxAa5rQSvSzbHNENCj
	 IH1RiBllT9s6UePbogiDVivKUFdTBCk+MwT88/lVXtn9YCOI9e/5PBCxTZKkvJDPRlR12
	 zYGYrVTFoz2qm0sjwS2atDLehY/IcB0gay5aPd4pakdbZjLDZS7lWBCeJ2fJKJGyONg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=whvwbAfrAXWwqI67pkYT7k+lGspXtDc173WEwnZIZaA=;
	b=IS5EK8rhhNHRGT4hc1OWWpFTcXa+Pzdi935CmgEanld5xC8yLEe+Oni5rAp0JFOA5nsL
	 oSpli7xsLN0auliDhIQ7mkMHWiVCNsyWPExzqoz88e25COXoqilx+mv23V8gPT8lOvCrR
	 xoajKQknfzAj2WtJtZR4HejPrEbu2BpigVf1MMrIoSE63F3NQs+6lYqoIwIyY30sBVRSl
	 5tXH+UATl0rljior6xO5FWKf7qXn/b++9tXnbQa9RsYMr8GzJ5kYXjgyO9pJ0AO3CPjW0
	 9RnJI3mX9vBx5phQtYMfuDhdivuV+HHWiWCn7rmrdKwxfiZ+DMkAZHMe7HreDj/UO2Q==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id E24E8606A320
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id A0FC41F008B5;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqp-49LF;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 11/85] libtraceevent utest: Add tests for tep_is_file_bigendian()
Date: Thu, 24 Dec 2026 16:30:03 -0500
Message-ID: <20261224213805.2312680-12-rostedt@goodmis.org>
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

Test that tep_is_file_bigendian() follows tep_set_file_bigendian(),
that a new handle takes the data to be in the host's byte order, that a
NULL handle gives false, and that the captured (little endian) records
are printed correctly only when the handle is set to little endian.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 34 ++++++++++++++++++++++++++++++++++
 1 file changed, 34 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index d0b9d7624544..bf71d786ad05 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -690,6 +690,39 @@ static void test_tep_kbuffer(void)
 	tep_free(tep);
 }
 
+static void test_file_endian(void)
+{
+	struct tep_handle *tep;
+	struct trace_seq s;
+
+	trace_seq_init(&s);
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* cap_tep_alloc() set the captured data to little endian */
+	CU_TEST(tep_is_file_bigendian(tep) == false);
+	tep_set_file_bigendian(tep, TEP_BIG_ENDIAN);
+	CU_TEST(tep_is_file_bigendian(tep) == true);
+
+	/* The captured little endian data is misread as big endian */
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) != 0);
+
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_is_file_bigendian(tep) == false);
+	CU_TEST(strcmp(cap_print(tep, &s, 1, "%s"), CAP_EV1_SWITCH_INFO) == 0);
+	tep_free(tep);
+
+	/* A new handle takes the data to be in the host's byte order */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_is_file_bigendian(tep) ==
+		(__BYTE_ORDER__ == __ORDER_BIG_ENDIAN__));
+	tep_free(tep);
+
+	CU_TEST(tep_is_file_bigendian(NULL) == false);
+	trace_seq_destroy(&s);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -716,4 +749,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "handle flags", test_flags);
 	CU_add_test(suite, "handle references", test_handle_ref);
 	CU_add_test(suite, "kbuffer of a handle", test_tep_kbuffer);
+	CU_add_test(suite, "file endianness", test_file_endian);
 }
-- 
2.53.0

