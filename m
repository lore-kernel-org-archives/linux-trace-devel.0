Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=C8U1lDORuvT919YcrWhL1bNIdtFINdnq4mcSkmnKVgNN1BUe9ng8GXg5EXj6E/JmlirK
	 3VCnbcJf0nVyoy0/2NHiN5dVSs7Z8BV/4aw08P6FdoGvXudzjI5x/yIMqeUvNSwnMH8xu
	 tW1UOHWoIBdGwUQmmpPnRGnnHpvDxlFey3hwu2K8M3ACxcKUIZO14olNcJwYILw1QZ1Vi
	 p34Rs9u3nGqxwPMpBBBkUPPrPnHGKqQVN6UtzQakarxVhD+GSaujSi017vdCz1fjKZAER
	 uNxAQw+XEYRMGUg8TMrFbuoSBrIKbDVVDjDetUO2LLM5IFV50gSbStlSAXbuzQ6cXGw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=IiIPFPTGyNIpOXnbLhAaAuOc0utnhHclq57Uyft/q9U=;
	b=ZjKpsclIGC37zpkC7skJUKNc8kM1vyT5bXPrmTO0qA8nQnIO2VtRss6jFBKQYNLG5mtt
	 Bp5/jiz+ybv/vSg6f/eu+953/sl9DnG0i2+5qR1Rc0YftOMloYD/yfEgCWUCsMkj8GAfA
	 Z+SoAvNdwA1tBCrj8GUOxFrk5pdV7+LHOQ7dhUr5dRoIdpAUTMlhBReuZbRzi6w7h23LV
	 thueEYlilXUoB2O3czTTyTA7EejkFzOQyOHJWoVFWMZkGbdvwjpTt7zVWdHGWPKEchBrg
	 EFvQC+DBm/2kstv5w4llL52z9j0nLKIVbXiN0R8sl/gmlt2jBIih7S2wDAPozXNeNkA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 13035606A680
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 05F891F000E8;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrf-1WkS;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 24/85] libtraceevent utest: Add tests for tep_read_number_field()
Date: Thu, 24 Dec 2026 16:30:16 -0500
Message-ID: <20261224213805.2312680-25-rostedt@goodmis.org>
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

Test that tep_read_number_field() reads the 1, 2, 4 and 8 byte fields
of the captured sched_wakeup and sched_switch records as their raw data
holds them, and fails, leaving the value alone, for an array field and
for a NULL field.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 54 ++++++++++++++++++++++++++++++++++++
 1 file changed, 54 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 89c559b9516a..2cbd5f615be6 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1351,6 +1351,59 @@ static void test_field_get_val(void)
 	trace_seq_destroy(&s);
 }
 
+static void test_read_number_field(void)
+{
+	struct tep_format_field *field;
+	unsigned long long val;
+	struct tep_handle *tep;
+	struct tep_event *event;
+	const unsigned char *data;
+	int i;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	event = tep_find_event(tep, CAP_SCHED_WAKEUP_ID);
+	CU_TEST_FATAL(event != NULL);
+
+	/* All the captured sched_wakeup events */
+	for (i = 0; i < CAP_NR_EVENTS; i++) {
+		if (cap_events[i].type != CAP_SCHED_WAKEUP_ID)
+			continue;
+		data = cap_data(i);
+
+		field = tep_find_any_field(event, "common_type");
+		CU_TEST(tep_read_number_field(field, data, &val) == 0);
+		CU_TEST(val == CAP_SCHED_WAKEUP_ID);
+		field = tep_find_any_field(event, "common_flags");
+		CU_TEST(tep_read_number_field(field, data, &val) == 0);
+		CU_TEST(val == (unsigned long long)cap_events[i].flags);
+		field = tep_find_any_field(event, "pid");
+		CU_TEST(tep_read_number_field(field, data, &val) == 0);
+		CU_TEST(val == cap_le32(data + 24));
+		field = tep_find_any_field(event, "prio");
+		CU_TEST(tep_read_number_field(field, data, &val) == 0);
+		CU_TEST(val == cap_le32(data + 28));
+		field = tep_find_any_field(event, "target_cpu");
+		CU_TEST(tep_read_number_field(field, data, &val) == 0);
+		CU_TEST(val == 0);
+	}
+
+	/* An 8 byte field */
+	event = tep_find_event(tep, CAP_SCHED_SWITCH_ID);
+	CU_TEST_FATAL(event != NULL);
+	field = tep_find_field(event, "prev_state");
+	CU_TEST(tep_read_number_field(field, cap_data(9), &val) == 0);
+	CU_TEST(val == 0x80);
+
+	/* Not a number */
+	val = 1234;
+	field = tep_find_field(event, "prev_comm");
+	CU_TEST(tep_read_number_field(field, cap_data(9), &val) == -1);
+	CU_TEST(tep_read_number_field(NULL, cap_data(9), &val) == -1);
+	CU_TEST(val == 1234);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1388,4 +1441,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "event field lists", test_event_fields);
 	CU_add_test(suite, "find event fields", test_field_find);
 	CU_add_test(suite, "get field values", test_field_get_val);
+	CU_add_test(suite, "read number fields", test_read_number_field);
 }
-- 
2.53.0

