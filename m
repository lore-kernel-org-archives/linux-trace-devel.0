Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=K6xg3Ue63E3Kzq658A56H1uhJbhWtbcgq7Uat8eV6oC2eLdRgvXPhiRdiZ4iwoDmYDOY
	 t//d86z4YXXdkRT5HYwOudjV5cClZtSQ/FerXKcltL0g4vBr45+bkh0pgKSMsO0xpSqDa
	 6g1CL1WeRp4QzIA+HjXVc+8/7T8mjoJHEdgdaphvZ/nczpnyQTwHwNAnlTmPBB02Edcw7
	 FJOYxZhc1kASQHU/ykYEasZuUppOr+IXfd/a0YBoCXv10bJclR4Qw+kd6oNyzS/deMTKv
	 wVjA47kNVtAgTAruk09YRU3vlKctk3s2hxeKtH8pM+ws6DPm31s92cFHejAJSYVip/g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=EwBhiKeaWuWtglQP4ujdvyG6W0b29hTL6ofNfCfaC+8=;
	b=rRSkW3hBnz0Gj8cTRLsb94avM8d+Fb4jCnYnh86iX1Y7Eo4h2VMeSwraSsMVfVYN2Ytv
	 UDvkmkZWXLdVHOw981260mQvlMoP+7pRborqcvZK+G7tAzDEjkNZETyIPucZy8QVTOy1V
	 BSHPNNm9h8NAz4HhBT6taMuo6RxW0JjBtZSeO67EMuwDH9lKtABFuqoFOq+v9BWP7CKyP
	 80ZtuIrAdzgoJvQ4pm8Upr2nu0cAD8VWVrpGW8TP6Iu1J+M8sXs3GGemyT0est1B/+ojk
	 VKY6WQxP5+LMJilX+1hMoUkPN4ABGAOemq27Uhyza6giUai1mnDyfmBWEHT2cmAeJUw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 8B8F0606A697
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 7DEBA1F00AED;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009ht4-3at2;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 42/85] libtraceevent utest: Add tests for reading kbuffer events
Date: Thu, 24 Dec 2026 16:30:34 -0500
Message-ID: <20261224213805.2312680-43-rostedt@goodmis.org>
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

Test kbuffer_read_event(), kbuffer_next_event(), kbuffer_read_at_offset(),
kbuffer_curr_index(), kbuffer_curr_offset(), kbuffer_curr_size() and
kbuffer_event_size() with the captured sub-buffer: every event is read
in order with its timestamp, reading again returns the same event, the
offsets and sizes match the event headers decoded from the raw data,
and NULL is returned after the last event and before a sub-buffer is
loaded. kbuffer_read_at_offset() returns the event at the offset of its
header or anywhere inside it, the first event for an offset before it,
NULL past the last one, and leaves the kbuffer at the returned event.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 81 ++++++++++++++++++++++++++++++++++++
 1 file changed, 81 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 9ea5e77bed6d..75eccc6c636b 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2462,6 +2462,86 @@ static void test_kbuffer_create(void)
 	kbuffer_free(NULL);
 }
 
+static void test_kbuffer_read(void)
+{
+	const struct cap_event *ev;
+	unsigned long long ts;
+	struct kbuffer *kbuf;
+	void *data;
+	int i;
+
+	kbuf = kbuffer_alloc(KBUFFER_LSIZE_8, KBUFFER_ENDIAN_LITTLE);
+	CU_TEST_FATAL(kbuf != NULL);
+	CU_TEST(kbuffer_read_event(kbuf, &ts) == NULL);
+	CU_TEST(kbuffer_next_event(kbuf, &ts) == NULL);
+
+	CU_TEST(kbuffer_load_subbuffer(kbuf, (void *)cap_subbuf) == 0);
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		ev = &cap_events[i];
+		ts = 0;
+		CU_TEST(kbuffer_read_event(kbuf, &ts) == cap_data(i));
+		CU_TEST(ts == ev->ts);
+		/* Reading again gives the same */
+		CU_TEST(kbuffer_read_event(kbuf, NULL) == cap_data(i));
+		/* All the captured events have a 4 byte header */
+		CU_TEST(kbuffer_curr_offset(kbuf) == ev->offset);
+		CU_TEST(kbuffer_curr_index(kbuf) == ev->offset - 16);
+		CU_TEST(kbuffer_event_size(kbuf) == ev->size);
+		CU_TEST(kbuffer_curr_size(kbuf) == ev->size + 4);
+		CU_TEST(kbuffer_missed_events(kbuf) == 0);
+
+		ts = 0;
+		data = kbuffer_next_event(kbuf, &ts);
+		if (i + 1 < CAP_NR_EVENTS) {
+			CU_TEST(data == cap_data(i + 1));
+			CU_TEST(ts == cap_events[i + 1].ts);
+		} else {
+			CU_TEST(data == NULL);
+		}
+	}
+	CU_TEST(kbuffer_read_event(kbuf, &ts) == NULL);
+	CU_TEST(kbuffer_next_event(kbuf, &ts) == NULL);
+
+	/* Reading at the offset of each event, in any order */
+	for (i = CAP_NR_EVENTS - 1; i >= 0; i -= 3) {
+		ev = &cap_events[i];
+		ts = 0;
+		CU_TEST(kbuffer_read_at_offset(kbuf, ev->offset, &ts) ==
+			cap_data(i));
+		CU_TEST(ts == ev->ts);
+		CU_TEST(kbuffer_curr_offset(kbuf) == ev->offset);
+		/* The kbuffer is now at that event */
+		ts = 0;
+		CU_TEST(kbuffer_read_event(kbuf, &ts) == cap_data(i));
+		CU_TEST(ts == ev->ts);
+		data = kbuffer_next_event(kbuf, &ts);
+		CU_TEST(data == (i + 1 < CAP_NR_EVENTS ? cap_data(i + 1) : NULL));
+	}
+
+	/* Offsets inside an event give that event */
+	ev = &cap_events[5];
+	CU_TEST(kbuffer_read_at_offset(kbuf, ev->offset + 2, &ts) == cap_data(5));
+	CU_TEST(ts == ev->ts);
+	CU_TEST(kbuffer_read_at_offset(kbuf, ev->offset + 4, &ts) == cap_data(5));
+	CU_TEST(ts == ev->ts);
+	CU_TEST(kbuffer_read_at_offset(kbuf, ev->offset + 4 + ev->size - 1,
+				       &ts) == cap_data(5));
+	CU_TEST(ts == ev->ts);
+	CU_TEST(kbuffer_read_at_offset(kbuf, ev->offset + 4 + ev->size,
+				       &ts) == cap_data(6));
+
+	/* An offset from the sub-buffer start, before the first event */
+	CU_TEST(kbuffer_read_at_offset(kbuf, 0, &ts) == cap_data(0));
+	CU_TEST(ts == cap_events[0].ts);
+
+	/* Past the last event */
+	CU_TEST(kbuffer_read_at_offset(kbuf, 16 + CAP_SUBBUF_COMMIT,
+				       &ts) == NULL);
+	CU_TEST(kbuffer_read_at_offset(kbuf, CAP_SUBBUF_SIZE, NULL) == NULL);
+
+	kbuffer_free(kbuf);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2511,4 +2591,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "print helper functions", test_print_function);
 	CU_add_test(suite, "event filters", test_filter);
 	CU_add_test(suite, "kbuffer create", test_kbuffer_create);
+	CU_add_test(suite, "kbuffer read", test_kbuffer_read);
 }
-- 
2.53.0

