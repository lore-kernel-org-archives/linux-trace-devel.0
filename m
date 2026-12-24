Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=oGp30dEikX/+nn7du+xlu7W2k5SxMpVZtHwV+ZLJYz3pnR9Z8nyeMbRUXODGb8WnqNCI
	 1S9KTPGhA2hlhBayWzxaCsvvq2xn+2TIrGLomgQ9O9M5hEo/Ney7FfK4p/W462ipNmC8W
	 M6uWoMEaXiJrsJOLIUYUE4uDaaZdsxtpM/TbDBU9Ub3Dg0cdUSrj0TJFYkUjp5gH88fuZ
	 DB1Pt3e/jbyaj73YkDJ4qu/TEs3RrtyVRxs+DmSjkQ8VZkrO2pdUmpH8HR9zIFKEpsCy3
	 Pukcnz/VMou+eMgXv+7Y8N9cOl36KNEsXAb5AlarV0sTQufkUERMjJDp8uT67kiCDsg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=Ls1eab5Hf2qjDCJZuH8ekQqMGob4RD6lFoYHGo8oRiI=;
	b=5hwZ4ZB2FCnSOzvy9fTtU5TO+oI5+Y2LkONqO93TG3+yjUUsVBr8WgmVQzxX7kWYMYFr
	 DS1ewEO1JFMk3cbZlcHlhnSu2tmfUk/pygr17CKXtCK0ttzaVKSA9Tj+0VZ7Vy/mDGU+7
	 STYZ5CxQR2t0PFHelzjzI/Q0mLpXBA+uz/FIQtBSbDL860kZv2LfUcXnrrSmg0IE+hWc7
	 u0GKcMGBOnjbSI9HvmKcXwPXMPLPN67ocYJIyrBMhyrkuzCfZ7KsIB/yo77cv/MdX3qZZ
	 8bGjxN9FpIidWACxueQeOdPeHpRz/sx0rLvEf7h80hR4+rsrNXSGFN4E+S8fg6zD2EA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 92647606A6AA
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 844031F0154C;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hw8-3ev4;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 80/85] libtraceevent: Do not crash on a string compare of the CPU in a filter
Date: Thu, 24 Dec 2026 16:31:12 -0500
Message-ID: <20261224213805.2312680-81-rostedt@goodmis.org>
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

A number field compared with a string, as in next_pid == "0x3e", is
matched as its value printed in hex, by get_field_str(). That reads the
value with the field's event. But the CPU of the record, "CPU" in a
filter, is not a field of an event: it has no event, and
"CPU == \"1\"" or "CPU =~ \"1\"" crash on the first record matched.

Use the event of the record, which test_str() has, as the number
compares do. The CPU is then matched as its value in hex, like any
number field.

Add CPU string compares to the filter syntax unit test, which crashes
without this change.

Fixes: c42387469576 ("tools lib traceevent: Add filter on task CPU id")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 8 ++++----
 utest/traceevent-api-utest.c | 4 ++++
 2 files changed, 8 insertions(+), 4 deletions(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 8d453e904126..6b7e432eb9b7 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1832,9 +1832,9 @@ static int test_num(struct tep_event *event, struct tep_filter_arg *arg,
 	}
 }
 
-static const char *get_field_str(struct tep_filter_arg *arg, struct tep_record *record)
+static const char *get_field_str(struct tep_event *event, struct tep_filter_arg *arg,
+				 struct tep_record *record)
 {
-	struct tep_event *event;
 	struct tep_handle *tep;
 	unsigned long long addr;
 	const char *val = NULL;
@@ -1867,7 +1867,7 @@ static const char *get_field_str(struct tep_filter_arg *arg, struct tep_record *
 		}
 
 	} else {
-		event = arg->str.field->event;
+		/* The record's event: the CPU field has none */
 		tep = event->tep;
 		addr = get_value(event, arg->str.field, record);
 
@@ -1893,7 +1893,7 @@ static int test_str(struct tep_event *event, struct tep_filter_arg *arg,
 	if (arg->str.field == &comm)
 		val = get_comm(event, record);
 	else
-		val = get_field_str(arg, record);
+		val = get_field_str(event, arg, record);
 
 	switch (arg->str.type) {
 	case TEP_FILTER_CMP_MATCH:
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 038dcb9abf09..231669e34556 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2480,6 +2480,10 @@ static void test_filter_syntax(void)
 		strstr(buf, "Unbalanced number of '('") != NULL);
 	tep_filter_free(filter);
 
+	/* CPU compared as a string, as its value in hex (record 1 is on CPU 0) */
+	check_filter(tep, "CPU == \"0x0\"", "CPU == \"0x0\"", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "CPU =~ \"1\"", "CPU =~ \"1\"", TEP_ERRNO__FILTER_MISS);
+
 	/* A bad string compare frees what was parsed (checked by valgrind) */
 	check_filter(tep, "prev_comm < \"ab\"", NULL, 0);
 	check_filter(tep, "prev_comm > 'i'", NULL, 0);
-- 
2.53.0

