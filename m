Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=gIIcuZTIHd/ofe8LHyY8FQzxgW9I99tBO6xj0uwUSIGwNlS044OjdoJByz0JcI/c6F/9
	 PVfpFcafKt0Bb8vSZhI6sWPjGhDx4lxwmVbPOjE0EvECagHSaQRfpUzwGmN9bBs67LEM1
	 M/A+dcpSXQ2u+xzj2ftBYWc7nZh3mEZDrKVBiXdsS20SfxsZVUNPsSfAAnpUG+XwH8uOR
	 HgOpu+Nr2ArCnPEu5aXhoaRbtil78DLEJppomu7QXHkTH39ty8N852S6v3kiagj8uvkZa
	 Qdr4/aQRd/DM100jnaEpxZ0dSjO8CPBQpvhC3L5V1FlIikbYZ3YYGCWsmCnVsNsJnug==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=a3qOIQVUWOOrsVrPCeSOKpE9BJh1x+nN62Zab9loZE8=;
	b=FGjUfpBiYakLWn1ZbVnD/aB/FSe6tzznOtmQ7SMHAd4SO8Z5rMsC+aLLH9QotOIU78IB
	 T6YLC9mzkhh5Fy5A9sEuAWW6u9Mt1TzqrKah2vT1fkWvFychRWDwFCwnQItSBwWRUQnIE
	 ZCu05/yVLV/RtR0Q7SE4Dsv11D9nhCB+EZkdnu1cUHh05xQ62uU6dD19kilaa2EESxiOw
	 PJV6EJzqHMxJXivG3r0yzKvdhgdygOcoHrlTHzSDwno2Hnl+yGOI5II6DuKOKz1aoHLKg
	 LMSGFVZqg/wHuWfJ7WpdJsZDs6R9AKWu5UVZf0aBDbyGZrFKpz8ePOfEb3Se6JX/pUA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id F00EC606A33F
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id CC5AE1F000DE;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrD-0hig;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 17/85] libtraceevent utest: Add tests for getting events by index
Date: Thu, 24 Dec 2026 16:30:09 -0500
Message-ID: <20261224213805.2312680-18-rostedt@goodmis.org>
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

Test tep_get_events_count(), tep_get_first_event() and tep_get_event():
a new handle has no events, the handle with the captured formats has
three, kept in the order of their IDs, and an index out of range
(including a negative one) or a NULL handle gives NULL.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 45 ++++++++++++++++++++++++++++++++++++
 1 file changed, 45 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 59ef5e06d2d0..b7d98b6bec8a 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -903,6 +903,50 @@ static void test_loglevel(void)
 	tep_free(tep);
 }
 
+static void test_event_get(void)
+{
+	struct tep_handle *tep;
+	struct tep_event *event;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	/* No events */
+	CU_TEST(tep_get_events_count(tep) == 0);
+	CU_TEST(tep_get_first_event(tep) == NULL);
+	CU_TEST(tep_get_event(tep, 0) == NULL);
+	tep_free(tep);
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_get_events_count(tep) == 3);
+
+	/* The events are kept sorted by ID */
+	event = tep_get_first_event(tep);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(event->id == CAP_PRINT_ID);
+	CU_TEST(strcmp(event->name, "print") == 0);
+	CU_TEST(tep_get_event(tep, 0) == event);
+
+	event = tep_get_event(tep, 1);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(event->id == CAP_SCHED_SWITCH_ID);
+	CU_TEST(strcmp(event->name, "sched_switch") == 0);
+
+	event = tep_get_event(tep, 2);
+	CU_TEST_FATAL(event != NULL);
+	CU_TEST(event->id == CAP_SCHED_WAKEUP_ID);
+	CU_TEST(strcmp(event->name, "sched_wakeup") == 0);
+
+	/* Out of range */
+	CU_TEST(tep_get_event(tep, 3) == NULL);
+	CU_TEST(tep_get_event(tep, -1) == NULL);
+	tep_free(tep);
+
+	CU_TEST(tep_get_events_count(NULL) == 0);
+	CU_TEST(tep_get_first_event(NULL) == NULL);
+	CU_TEST(tep_get_event(NULL, 0) == NULL);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -934,4 +978,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "read numbers", test_read_number);
 	CU_add_test(suite, "error strings", test_strerror);
 	CU_add_test(suite, "log level", test_loglevel);
+	CU_add_test(suite, "get events", test_event_get);
 }
-- 
2.53.0

