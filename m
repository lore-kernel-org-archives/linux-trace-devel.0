Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148288;
	b=gdxk+TaaSa1FmlSxTquX3ntBvw1a0D4+yyXfzW5r2QwMfZCC+ebmQS+VoXmDYq+Bsl70
	 7SleI4SA1mBQt69IB156H+tBkP59gXekwmxqEjhSmMcoZ9LV0VNwSxQI9npjPLGtgjV1H
	 NxhyqO44CBZ52y/J7FwaltekxF2SP7/mLApQ6LzkZDDYIkLOtYRdMGWKzjuhcD9LpMvt2
	 KwjUoueKzVzXcr/+Oxk4EubjHG6+JPqnnNs2ABOOZkzfvNLG7HW7fMVo/IF0GrQDoa8uA
	 +VKmW/dpTgax6DS7Q194h4jB1dps6JRkcIYpfNzq5BlNWU/PxXfVQvx+bHqk7o7aqnw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148288;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=L8EqsReFpKwRMGfpjrJacL3tLluHumVQGnq101fOI3o=;
	b=3/p7O7Zq48mWJy6Xuo8dM281i6DQTJhVwKEtHMxuH+ZUi43RKaRsbhRp48yeqB6NyCGq
	 laXc7GTLjMeHvM2SzwLjwtRp9tiJurp4DqtiI4HZnqFSZNh4T7I953DM3D7oQz0Ag019G
	 I28IbpQ3lfIXy7NSlvlLK9IwhPixfw+h8OLi/39lKn6Z+IL6HGs20M2DtGCmYTItXdKK2
	 eDWPH+tmpoRpPzMKcHwcqZt9Vpgy923cI8SlSm15fKcJdh4nufBhAlDN/6XEkF2lL/Kx1
	 OflGqz/SvQo+1ANz+u7fLsMnAzs1+XhUkJbuyHEwmIW6xnqOkvY4H+N4fAwcjiYtnxw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id D1DED606A336
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 8908B1F008B0;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hqZ-3dGv;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 07/85] libtraceevent utest: Add tests for tep_get_long_size()
Date: Thu, 24 Dec 2026 16:29:59 -0500
Message-ID: <20261224213805.2312680-8-rostedt@goodmis.org>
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

Test that tep_get_long_size() returns 0 before a long size is set, the
size set by tep_set_long_size() after, and 0 for a NULL handle.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 17 +++++++++++++++++
 1 file changed, 17 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 29be6b13c144..9f79afb541b6 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -521,6 +521,22 @@ static void test_page_size(void)
 	CU_TEST(tep_get_sub_buffer_commit_offset(NULL) == -1);
 }
 
+static void test_long_size(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_get_long_size(tep) == 0);
+	tep_set_long_size(tep, 4);
+	CU_TEST(tep_get_long_size(tep) == 4);
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+	CU_TEST(tep_get_long_size(tep) == CAP_LONG_SIZE);
+	tep_free(tep);
+
+	CU_TEST(tep_get_long_size(NULL) == 0);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -542,4 +558,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "load modules", test_load_modules);
 	CU_add_test(suite, "header page information", test_header_page_info);
 	CU_add_test(suite, "page and sub-buffer sizes", test_page_size);
+	CU_add_test(suite, "long size", test_long_size);
 }
-- 
2.53.0

