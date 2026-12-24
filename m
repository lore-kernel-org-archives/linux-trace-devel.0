Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=hAf/vNFTI835fbvo+Fwl0MbYqK8noLS5gAPc+P4C9YeTSNpFn8yIiUFubMIMlaEDjpm9
	 9az/rp7au0gkVtdyxfkxQSPcq7+5O9jKtoCYoX3/R35wlGeVWWWSOoHK5GLZ1AjGb2ZL1
	 RXUqbAfeeqqSGXf6JFsTy2xtIg8fPKUKOVOAiBpw4krCgMwfN/XzG1jmrw97tApiSd63F
	 rD3IRXY1OEDoFjTxxoqIOZzOJpPHXfUfZqV2SCK7FrnfoxnG7/3nuKghuc0aduCyDYApP
	 bDkfGks4GmhqWKSQDH1hfaD1zq0JUhYsqlthux+CEuGbmtRp32frjretIpCm9+FuYzw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=VM79RsuRsH0jjenH2coztb+RCUIVM5xKh5mN5RSMg0Q=;
	b=BXmkBuFM04FH0UaT8X3qTLdZBOZ4TZXXSSa48ojR1x+n81VZ/GNHlNv+SAMLTDMaO9QG
	 m74vx3q5VSFIukYCf8v64itpW39apXetzgwwvfc9o6lFRv5oZzDMLG3lD1LzTxvyLmkIF
	 H91FqO48ZpoS9pTJk1gfo3dQsMW1L75zcIcQ6XHz1V92UNyR7Jbf0QiMdDyCMDyGJyr1k
	 wUZn4EyxWUnC7g+v2jvoWz8LgyuSlIPJEB2r3plth4Oj8fXJDIZzKAZwW2tE1nzL8fyYU
	 tKqGBIFgBfHwjHEUPwtBtjNG0LLc3igA37G9NWQMDGbHH8sRjijjjCmccZiaWhTcH3w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 98ECB606A6BE
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 8ACBC1F00AFB;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hwI-3sPc;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 82/85] libtraceevent: Sign extend 1 byte signed fields where char is unsigned
Date: Thu, 24 Dec 2026 16:31:14 -0500
Message-ID: <20261224213805.2312680-83-rostedt@goodmis.org>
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

get_value() sign extends a signed field of a filter by casting it to the
signed type of its size, but for a 1 byte field it uses char, which is
unsigned on arm, powerpc and s390. There, a signed 1 byte field holding
-1 is read as 255, and does not match "v == 0xffffffffffffffff".

Cast to signed char.

Add a filter on a 1 byte signed field to the unit tests, which fails 2
checks without this change when built with -funsigned-char.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           |  2 +-
 utest/traceevent-api-utest.c | 42 ++++++++++++++++++++++++++++++++++++
 2 files changed, 43 insertions(+), 1 deletion(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index a9132cf5f8f0..66e226c1acb5 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1703,7 +1703,7 @@ get_value(struct tep_event *event,
 
 	switch (field->size) {
 	case 1:
-		return (char)val;
+		return (signed char)val;
 	case 2:
 		return (short)val;
 	case 4:
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index a6405475e513..09f5e69f522e 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2358,6 +2358,47 @@ static void check_filter(struct tep_handle *tep, const char *str,
 	tep_filter_free(filter);
 }
 
+/* An event with a 1 byte signed field */
+static const char s8_format[] =
+	"name: s8_event\n"
+	"ID: 902\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:s8 v;\toffset:8;\tsize:1;\tsigned:1;\n"
+	"\n"
+	"print fmt: \"v=%d\", REC->v\n";
+
+/* A 1 byte signed field is sign extended, also where char is unsigned */
+static void test_filter_s8(void)
+{
+	unsigned char data[16] = { 0 };
+	struct tep_record record = { .data = data, .size = sizeof(data) };
+	unsigned short type = 902;
+	struct tep_event_filter *filter;
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_parse_event(tep, s8_format, strlen(s8_format), "test") == 0);
+	memcpy(data, &type, sizeof(type));
+	data[8] = 0xff;
+
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"s8_event: v == 0xffffffffffffffff") == 0);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MATCH);
+	tep_filter_reset(filter);
+	CU_TEST(tep_filter_add_filter_str(filter, "s8_event: v == 255") == 0);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MISS);
+	tep_filter_free(filter);
+	tep_free(tep);
+}
+
 static void test_filter_syntax(void)
 {
 	struct tep_event_filter *filter;
@@ -4093,6 +4134,7 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "print helper functions", test_print_function);
 	CU_add_test(suite, "event filters", test_filter);
 	CU_add_test(suite, "filter syntax", test_filter_syntax);
+	CU_add_test(suite, "filter 1 byte signed field", test_filter_s8);
 	CU_add_test(suite, "kbuffer create", test_kbuffer_create);
 	CU_add_test(suite, "kbuffer read", test_kbuffer_read);
 	CU_add_test(suite, "kbuffer timestamps", test_kbuffer_timestamp);
-- 
2.53.0

