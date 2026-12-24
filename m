Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=Rhtgf+l1FzCvHswmMc5Fr0cJZVxdwV5JsNKkfJ9ItKxkWSdydxgmb2X8OGaEdSfwiZ5u
	 K/xwbradhtOQ6jhIxEh9/RCgag/J/2bJihtl5CAW2T5XOO9Rxfzei0DzPAPhMYFlDSkrt
	 60wf6AI+RegCzQJ8T1tjU8pGbDog8pDZCXQDSf/Ue74BQUnClIr8TFDNuO/D8vY/rF7f+
	 mrhRG2HCkq5EbBaUPJz2AlqzhRbaE/dOjGyWKx6Pmqx3k7PC8nym49c44pdvQ55qHXDJS
	 uoYmatxCRol44xKsqpFrGh5I/hpNdc1LIwJZ6+8jAeTnWTrNGigm4ijNY4sx+w2tJCw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=7YlFvWUbVyBKqgtqM/sOimUEVacsGTDvvllxky/i540=;
	b=kMKW+pa4ZWvAejzc2xFLXGHhA7QReQO9n2mdaXNOhEelYYdR8zxBgkN0yhvZ8oOKyoxW
	 ErfW0zRyLuqmGNM0fojBj1T5RMOKm4JlOc0pZfWruDwOaNrzX18Jbw0CkPPEMYKYyJwe8
	 ry1+DvKDN5BIld4EqoDNZL/e1R3XkpjCMsOnR3n7gYruibzz0FmbLUCjeK5GcxmltWXtb
	 N5yX2adQcnVIB6+crZ3Xy0DUrFcMGLUOhXBEbyDHjWpyxn7yZdPIM2vmtmCVuxc8XxX4Z
	 fgviXyfjHByyDXIA7bgPxzDEcFTzAwUVtRvGNYFUAovTe6lJTKP8fss59LJJ4qJO6eQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 887F4606A690
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 722561F000E8;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsv-3N9A;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 40/85] libtraceevent utest: Add tests for kbuffer creation and sub-buffers
Date: Thu, 24 Dec 2026 16:30:32 -0500
Message-ID: <20261224213805.2312680-41-rostedt@goodmis.org>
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

Test kbuffer_dup(), kbuffer_refresh(), kbuffer_start_of_data(),
kbuffer_subbuffer() and kbuffer_subbuffer_size() with the captured
sub-buffer:

- Before a sub-buffer is loaded, kbuffer_subbuffer() returns NULL and
  kbuffer_refresh() fails; after it, the loaded sub-buffer, the end of
  its last event and the offset of its first event are returned.

- A duplicate points to the same sub-buffer and event, and reads the
  rest of the events without moving the original.

- With a copy of the sub-buffer whose commit only covers the first 10
  events, reading stops after them; once the commit covers all events,
  kbuffer_refresh() lets the rest be read, whether the reader was past
  the end or in the middle of the events.

The events read are checked against the offsets and timestamps decoded
from the raw sub-buffer.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 112 +++++++++++++++++++++++++++++++++++
 1 file changed, 112 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index d1cac9f234d9..9ea5e77bed6d 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2351,6 +2351,117 @@ static void test_filter(void)
 	tep_free(tep);
 }
 
+static void put_le32(unsigned char *p, unsigned int val)
+{
+	int i;
+
+	for (i = 0; i < 4; i++)
+		p[i] = val >> (i * 8);
+}
+
+static void put_le64(unsigned char *p, unsigned long long val)
+{
+	put_le32(p, val);
+	put_le32(p + 4, val >> 32);
+}
+
+/* Read the captured events from @kbuf, starting at event @i */
+static int read_cap_events(struct kbuffer *kbuf, const unsigned char *subbuf,
+			   int i)
+{
+	unsigned long long ts;
+	void *data;
+
+	for (data = kbuffer_read_event(kbuf, &ts); data;
+	     data = kbuffer_next_event(kbuf, &ts), i++) {
+		if (i >= CAP_NR_EVENTS ||
+		    data != subbuf + cap_events[i].offset + 4 ||
+		    ts != cap_events[i].ts)
+			return -1;
+	}
+	return i;
+}
+
+static void test_kbuffer_create(void)
+{
+	static unsigned char subbuf[CAP_SUBBUF_SIZE];
+	struct kbuffer *kbuf, *dup;
+	unsigned long long ts;
+	int commit;
+
+	kbuf = kbuffer_alloc(KBUFFER_LSIZE_8, KBUFFER_ENDIAN_LITTLE);
+	CU_TEST_FATAL(kbuf != NULL);
+
+	/* Nothing loaded yet */
+	CU_TEST(kbuffer_subbuffer(kbuf) == NULL);
+	CU_TEST(kbuffer_refresh(kbuf) == -1);
+	CU_TEST(kbuffer_refresh(NULL) == -1);
+
+	CU_TEST(kbuffer_load_subbuffer(kbuf, (void *)cap_subbuf) == 0);
+	CU_TEST(kbuffer_subbuffer(kbuf) == cap_subbuf);
+	/*
+	 * The end of the last event: the commit of the sub-buffer, which
+	 * counts from the start of the data (after the 8 byte timestamp
+	 * and the 8 byte commit).
+	 */
+	CU_TEST(kbuffer_subbuffer_size(kbuf) == CAP_SUBBUF_COMMIT);
+	CU_TEST(cap_events[CAP_NR_EVENTS - 1].offset + 4 +
+		cap_events[CAP_NR_EVENTS - 1].size == 16 + CAP_SUBBUF_COMMIT);
+	/* The data starts with the first event */
+	CU_TEST(kbuffer_start_of_data(kbuf) == cap_events[0].offset);
+	CU_TEST(read_cap_events(kbuf, cap_subbuf, 0) == CAP_NR_EVENTS);
+
+	/* A duplicate is at the same place, but moves on its own */
+	CU_TEST(kbuffer_load_subbuffer(kbuf, (void *)cap_subbuf) == 0);
+	CU_TEST(kbuffer_next_event(kbuf, NULL) == cap_data(1));
+	CU_TEST(kbuffer_next_event(kbuf, NULL) == cap_data(2));
+	dup = kbuffer_dup(kbuf);
+	CU_TEST_FATAL(dup != NULL);
+	CU_TEST(kbuffer_subbuffer(dup) == cap_subbuf);
+	CU_TEST(kbuffer_subbuffer_size(dup) == CAP_SUBBUF_COMMIT);
+	CU_TEST(kbuffer_start_of_data(dup) == cap_events[0].offset);
+	CU_TEST(kbuffer_read_event(dup, &ts) == cap_data(2));
+	CU_TEST(ts == cap_events[2].ts);
+	CU_TEST(read_cap_events(dup, cap_subbuf, 2) == CAP_NR_EVENTS);
+	CU_TEST(kbuffer_read_event(kbuf, &ts) == cap_data(2));
+	CU_TEST(ts == cap_events[2].ts);
+	kbuffer_free(dup);
+
+	/*
+	 * A copy of the sub-buffer where only the first 10 events were
+	 * committed, as a reader may see it while the writer adds events.
+	 */
+	memcpy(subbuf, cap_subbuf, sizeof(subbuf));
+	commit = cap_events[10].offset - 16;
+	put_le64(subbuf + 8, commit);
+	CU_TEST(kbuffer_load_subbuffer(kbuf, subbuf) == 0);
+	CU_TEST(kbuffer_subbuffer_size(kbuf) == commit);
+	CU_TEST(read_cap_events(kbuf, subbuf, 0) == 10);
+	CU_TEST(kbuffer_read_event(kbuf, NULL) == NULL);
+
+	/* Nothing changed */
+	CU_TEST(kbuffer_refresh(kbuf) == 0);
+	CU_TEST(kbuffer_read_event(kbuf, NULL) == NULL);
+
+	/* The rest gets committed */
+	put_le64(subbuf + 8, CAP_SUBBUF_COMMIT);
+	CU_TEST(kbuffer_refresh(kbuf) == 0);
+	CU_TEST(kbuffer_subbuffer_size(kbuf) == CAP_SUBBUF_COMMIT);
+	CU_TEST(read_cap_events(kbuf, subbuf, 10) == CAP_NR_EVENTS);
+
+	/* Refreshing in the middle of the events */
+	put_le64(subbuf + 8, commit);
+	CU_TEST(kbuffer_load_subbuffer(kbuf, subbuf) == 0);
+	CU_TEST(kbuffer_next_event(kbuf, NULL) == subbuf + cap_events[1].offset + 4);
+	put_le64(subbuf + 8, CAP_SUBBUF_COMMIT);
+	CU_TEST(kbuffer_refresh(kbuf) == 0);
+	CU_TEST(read_cap_events(kbuf, subbuf, 1) == CAP_NR_EVENTS);
+
+	kbuffer_free(kbuf);
+	/* Can take NULL */
+	kbuffer_free(NULL);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2399,4 +2510,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "event handlers", test_event_handler);
 	CU_add_test(suite, "print helper functions", test_print_function);
 	CU_add_test(suite, "event filters", test_filter);
+	CU_add_test(suite, "kbuffer create", test_kbuffer_create);
 }
-- 
2.53.0

