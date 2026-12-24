Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=SdPEdm3UsIo3ZdWWr84eeM49G1JcA4yp8i/Rgc+AR+CCovjc21JtW3MPlBPxGOOUPQN8
	 tU4J/vmDVMszeRjCqRorhjJlhYQkRgvpGBJX0Oja4AetpBEAF2bb5l/uuMkWdfaUC9bpw
	 y0CL2KQ20Jag2MfyE3d5+mPozfzhH5X642n71YBzhivjeO19O1LqvdgCmjLQ+YXd/qlv7
	 iOdOFJSNRuuawv8a8ChSppdVCjshFQikigk3dIA5vY20jHlaJqRUZY2K8XfRGlkNG0+4S
	 yjZ2daLik1YLEhrM0PTmncOipjH98f6dHa7XicXfgKxLaCHpYPBn0s128GA3CulDDTw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=gkioaYw2wMeBnq0LMnR5e85wpnS6xijLVHeQ8xlF1oc=;
	b=BvVm/wPPqlc5T4qToUewJnUKtcD75tKKkrCbAUk90i5Ytcggvbzh4jtCKFct+VAkXsLX
	 X/9rtdFSbKLslzPcw49egyBVJz43NdR7sXEQMVzpscHj/hmVNV8cjTlcuHOuBh4iEilz/
	 QebWx3+6wH5/NnlFnAhuoAAxeZ+1H222VqnliEMXgpOiu1ql3mkZ2Gha6qLZ6Qw8g8jGE
	 BCIW3WtUCdvVTAL5DQEHek+ADJmF/I5frnjvj2gJzYiEgKnfwD+r9/A6jApxE837dAZ/b
	 MT9l924y3af7eKcLnDUy8h5eOCK3VWiCxGWYusTNY5FznVmSLRrKyUmBPJbOqAVWyJQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id A571B606A69E
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 963231F00AF1;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009ht8-3hqD;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 43/85] libtraceevent utest: Add tests for kbuffer timestamps
Date: Thu, 24 Dec 2026 16:30:35 -0500
Message-ID: <20261224213805.2312680-44-rostedt@goodmis.org>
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

Test kbuffer_timestamp() and kbuffer_subbuf_timestamp(): with the
captured sub-buffer, the sub-buffer timestamp is the one in its header
and the timestamp of each event, read in order or at its offset, is the
one decoded from the raw deltas. A sub-buffer made by the test, in
both little and big endian, checks that time extends add to the time
of the next event and absolute time stamps replace it.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 119 +++++++++++++++++++++++++++++++++++
 1 file changed, 119 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 75eccc6c636b..314fd7b14d5d 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2542,6 +2542,124 @@ static void test_kbuffer_read(void)
 	kbuffer_free(kbuf);
 }
 
+static void put_32(unsigned char *p, unsigned int val, bool big_endian)
+{
+	int i;
+
+	for (i = 0; i < 4; i++)
+		p[big_endian ? 3 - i : i] = val >> (i * 8);
+}
+
+static void put_64(unsigned char *p, unsigned long long val, bool big_endian)
+{
+	put_32(p + (big_endian ? 4 : 0), val, big_endian);
+	put_32(p + (big_endian ? 0 : 4), val >> 32, big_endian);
+}
+
+/* The 4 byte header of a ring buffer event */
+static void put_event_header(unsigned char *p, unsigned int type_len,
+			     unsigned int delta, bool big_endian)
+{
+	put_32(p, big_endian ? (type_len << 27) | delta :
+		   (delta << 5) | type_len, big_endian);
+}
+
+#define TS_SUBBUF	1000ULL
+#define TS_EXTEND	((3ULL << 27) + 7)
+#define TS_ABSOLUTE	5000000ULL
+
+/*
+ * A sub-buffer with an event 5 after the sub-buffer timestamp, a time
+ * extend, an event 2 after it, an absolute time stamp, and an event 10
+ * after that, each event with a 4 byte payload.
+ */
+static void make_ts_subbuf(unsigned char *subbuf, bool big_endian)
+{
+	unsigned char *data = subbuf + 16;
+
+	memset(subbuf, 0, 64);
+	put_64(subbuf, TS_SUBBUF, big_endian);
+	put_64(subbuf + 8, 40, big_endian);
+	put_event_header(data, 1, 5, big_endian);
+	put_32(data + 4, 0x11111111, big_endian);
+	put_event_header(data + 8, 30, TS_EXTEND & ((1 << 27) - 1), big_endian);
+	put_32(data + 12, TS_EXTEND >> 27, big_endian);
+	put_event_header(data + 16, 1, 2, big_endian);
+	put_32(data + 20, 0x22222222, big_endian);
+	put_event_header(data + 24, 31, TS_ABSOLUTE & ((1 << 27) - 1), big_endian);
+	put_32(data + 28, TS_ABSOLUTE >> 27, big_endian);
+	put_event_header(data + 32, 1, 10, big_endian);
+	put_32(data + 36, 0x33333333, big_endian);
+}
+
+static void test_kbuffer_ts_subbuf(bool big_endian)
+{
+	unsigned char subbuf[64];
+	unsigned long long ts;
+	struct kbuffer *kbuf;
+
+	make_ts_subbuf(subbuf, big_endian);
+	kbuf = kbuffer_alloc(KBUFFER_LSIZE_8, big_endian ?
+			     KBUFFER_ENDIAN_BIG : KBUFFER_ENDIAN_LITTLE);
+	CU_TEST_FATAL(kbuf != NULL);
+	CU_TEST(kbuffer_subbuf_timestamp(kbuf, subbuf) == TS_SUBBUF);
+	CU_TEST(kbuffer_load_subbuffer(kbuf, subbuf) == 0);
+	CU_TEST(kbuffer_subbuf_timestamp(kbuf, subbuf) == TS_SUBBUF);
+
+	CU_TEST(kbuffer_read_event(kbuf, &ts) == subbuf + 16 + 4);
+	CU_TEST(ts == TS_SUBBUF + 5);
+	CU_TEST(kbuffer_timestamp(kbuf) == TS_SUBBUF + 5);
+
+	/* The time extend is not an event, but adds to the time */
+	CU_TEST(kbuffer_next_event(kbuf, &ts) == subbuf + 16 + 20);
+	CU_TEST(ts == TS_SUBBUF + 5 + TS_EXTEND + 2);
+	CU_TEST(kbuffer_timestamp(kbuf) == TS_SUBBUF + 5 + TS_EXTEND + 2);
+
+	/* The absolute time stamp replaces the time */
+	CU_TEST(kbuffer_next_event(kbuf, &ts) == subbuf + 16 + 36);
+	CU_TEST(ts == TS_ABSOLUTE + 10);
+	CU_TEST(kbuffer_timestamp(kbuf) == TS_ABSOLUTE + 10);
+
+	CU_TEST(kbuffer_next_event(kbuf, &ts) == NULL);
+
+	/* Reading at an offset gives the time of that event */
+	CU_TEST(kbuffer_read_at_offset(kbuf, 16 + 16, &ts) == subbuf + 16 + 20);
+	CU_TEST(ts == TS_SUBBUF + 5 + TS_EXTEND + 2);
+	CU_TEST(kbuffer_timestamp(kbuf) == TS_SUBBUF + 5 + TS_EXTEND + 2);
+	kbuffer_free(kbuf);
+}
+
+static void test_kbuffer_timestamp(void)
+{
+	unsigned long long ts;
+	struct kbuffer *kbuf;
+	int i;
+
+	kbuf = kbuffer_alloc(KBUFFER_LSIZE_8, KBUFFER_ENDIAN_LITTLE);
+	CU_TEST_FATAL(kbuf != NULL);
+	CU_TEST(kbuffer_load_subbuffer(kbuf, (void *)cap_subbuf) == 0);
+	CU_TEST(kbuffer_subbuf_timestamp(kbuf, (void *)cap_subbuf) ==
+		CAP_SUBBUF_TS);
+	/* The timestamp of each captured event, as decoded from the deltas */
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		CU_TEST(kbuffer_read_event(kbuf, &ts) == cap_data(i));
+		CU_TEST(kbuffer_timestamp(kbuf) == cap_events[i].ts);
+		kbuffer_next_event(kbuf, NULL);
+	}
+	for (i = 0; i < CAP_NR_EVENTS; i += 7) {
+		kbuffer_read_at_offset(kbuf, cap_events[i].offset, NULL);
+		CU_TEST(kbuffer_timestamp(kbuf) == cap_events[i].ts);
+	}
+	/* The sub-buffer timestamp is not changed by reading events */
+	CU_TEST(kbuffer_subbuf_timestamp(kbuf, (void *)cap_subbuf) ==
+		CAP_SUBBUF_TS);
+	kbuffer_free(kbuf);
+
+	/* Time extends and absolute time stamps, in both byte orders */
+	test_kbuffer_ts_subbuf(false);
+	test_kbuffer_ts_subbuf(true);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -2592,4 +2710,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "event filters", test_filter);
 	CU_add_test(suite, "kbuffer create", test_kbuffer_create);
 	CU_add_test(suite, "kbuffer read", test_kbuffer_read);
+	CU_add_test(suite, "kbuffer timestamps", test_kbuffer_timestamp);
 }
-- 
2.53.0

