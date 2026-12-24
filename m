Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=YL11oL1SMKe2MyvfJPGfMz2ssA9AMn6mF0oB4vPyh8U77+RF9rW8zpT0nVs3Mil+INCY
	 4xqO6xgSORNw11SmerjQ7BrtBUtnr4Nl9BAORKnYTjjelB53kKi41TNjM5FQp2XXl/ldT
	 KXYC5WM2kB/w5uEkrLaUtfOwGDQH2g03bGHiGbZIdZ5qDQ+veouByFo6TdA5J4dhfWJvr
	 JhujorYrGJ1WVN68qUUMN559sqqDjM06cs/zTHlD/5dhVYOgGw8HXL6+8c7POl8oVXnqd
	 7k/wpMR8gGJm1wJdfO4MMKRTf+xqiOAERvXlI0/aVAHsZyn8S6YtONVkmcwlHX1K4mg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=/CNQxqZIgvAoJbEmJ52xf0VBG68UDoxeuUmaNVz5QPc=;
	b=DWQNjlr9Rs9dA8TOdT1BY/IKpcHICLCIF2otTGJJn/MLyLNPzbJJufPxrB+ZrlGFOQzN
	 DrJlwF9p32HdhZ2TrIIND/b7JCk24zgqljhlnhW5EIMdkqhL4eAQuhskjwzpXHTIEvdRf
	 mQfySHBO7gKjLEj2RDUU46Hc5w0oJDU1bTy3IJobhsHNxxPEfTTr4hX0eStxNm6M0wEVF
	 SDrhz1KC+Ogv1vXpFOjLPw9pwphu2W2/vpdTQ9rL4N/DTlZ+ZWDm/j65NHDA2nqA3xE4K
	 A6aM+BNCIv8JJImM+lOCl1XEbrKatRmmA4H7lWWx04PKdp8is+EylQZjBAUmsclNkKA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 4C175606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 3E46D1F00AF3;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvD-2Qge;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 69/85] libtraceevent: Fix a double free after a parenthesis in a filter
Date: Thu, 24 Dec 2026 16:31:01 -0500
Message-ID: <20261224213805.2312680-70-rostedt@goodmis.org>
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

When process_filter() has parsed a parenthesized expression into arg,
it adds it to the tree, to the right of current_op or as current_exp,
but leaves arg pointing to it. If the filter then fails before arg is
set to something else, the failure path frees the expression twice: in
the tree, and as arg.

"(next_pid == 1) == 2" and "(next_pid == 1) (prev_pid == 2)" do that,
with invalid reads and frees under valgrind.

Clear arg once the tree holds the expression.

Add both filters to the unit test. Under valgrind, the suite had 20
errors, invalid frees and reads, before this change, and none after it.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 2 ++
 utest/traceevent-api-utest.c | 6 ++++++
 2 files changed, 8 insertions(+)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 118e8e7965f5..1947e1a75902 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1036,6 +1036,8 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 
 				if (ret < 0)
 					goto fail;
+				/* The tree has it now */
+				arg = NULL;
 
 			} else { /* ')' */
 				if (!current_op && !current_exp)
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index d4401dacc746..6530b40fdfd2 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2460,6 +2460,12 @@ static void test_filter(void)
 	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 0);
 	CU_TEST(tep_filter_strerror(filter, 0, buf, sizeof(buf)) == -1);
 
+	/* A failure after a parenthesis */
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: (next_pid == 1) == 2") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: (next_pid == 1) (prev_pid == 2)") < 0);
+
 	/* A negated parenthesis, and an item after the last expression */
 	tep_filter_reset(filter);
 	CU_TEST(tep_filter_add_filter_str(filter,
-- 
2.53.0

