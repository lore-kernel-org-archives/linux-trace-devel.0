Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=ALfnO85ay7WE8w3oJxCT4JgPLFkAsOen7KJ4/rNNBKzukfW3k7FzHYOdSEdVQhLNhVRI
	 mxNGqJ4IQuVwuR6voPOtn3bm1WboZ5gcPt1w1PVx65mM7bO+dI1Bt6vYghkz7T8Ai26Vi
	 ez27uo/HaoNuXe1Mpk71zXhJO1mhx1WaJOz+ffQ4BFcCU3moogVdLDbaCYDaj+NMflzl+
	 jFF6wy7CwgkIr8uzQwkCtdmv81JbSLoVfqqnaMtn3xyxZ1C0jKUPc6M9Ipj0XqQR9MJrk
	 AnM92ZsFya1lyJ+ynGXXSL2kIgDnYz3JrDCpvuK5uenwscjm0vAs+9kYd+ae53X06RA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=mNvgOr5ed1K5Lgllvj5OoIp1/F08IEvafbn5ES/Y4c4=;
	b=nDBpujD3sX1tzzLrRZdOgGXiEDIMIrQNTuiruF8sZHHvDdmpBsX7RPLfXcZkv47G04yO
	 dW3p+ND4e3GcUScWpm5WMeGFDjmkRY32PLGKY8OyA5Y5hK1svUc6li1lzf7lcibT85d6W
	 ni/hsx2Sfr2SBdhudd82GZWbxc41ivS10CivlIXOvvTpnqiMXsnv4FBaVp2XE3k6rjUiL
	 0pE7nu1y7lOLro38b9Ir12YS8EO/tItv80y572IMYJj860lKS2OHFzdsfUONll5Ixbc1e
	 /228d8mFyhEJbgNSYz3fJXQr9xJ1DvYDqV2g+WZqhrkK5PZ5f0iEiLZ94G1WWCIGRSQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 07D4D606A324
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id E9FDC1F000DA;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrP-13Es;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 20/85] libtraceevent utest: Add tests for listing events
Date: Thu, 24 Dec 2026 16:30:12 -0500
Message-ID: <20261224213805.2312680-21-rostedt@goodmis.org>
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

Test tep_list_events() and tep_list_events_copy() with the captured
formats and an event added later: the lists are NULL terminated and
sorted by ID, by name (then system and ID) or by system (then name and
ID), the library's list includes events added after it was first
created and is the same array when asked for the same order again, the
copies are new arrays that do not change the library's list, and a
NULL handle gives NULL.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 82 ++++++++++++++++++++++++++++++++++++
 1 file changed, 82 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index aaf5d4bec465..e9d86f7f458d 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1022,6 +1022,87 @@ static void test_event_find(void)
 	tep_free(tep);
 }
 
+static const char zzz_event_format[] =
+	"name: aaa_event\n"
+	"ID: 700\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:int val;\toffset:8;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"print fmt: \"val=%d\", REC->val\n";
+
+/* Check that @list holds the events of IDs @ids (ending with -1), in order */
+static void check_event_list(struct tep_event **list, const int *ids)
+{
+	int i;
+
+	CU_TEST_FATAL(list != NULL);
+	for (i = 0; ids[i] >= 0; i++) {
+		CU_TEST_FATAL(list[i] != NULL);
+		CU_TEST(list[i]->id == ids[i]);
+	}
+	CU_TEST(list[i] == NULL);
+}
+
+static void test_event_list(void)
+{
+	/* Before and after adding zzz:aaa_event */
+	static const int by_id[] = { 5, 114, 116, -1 };
+	static const int by_id2[] = { 5, 114, 116, 700, -1 };
+	/* print, sched_switch, sched_wakeup; aaa_event goes first */
+	static const int by_name2[] = { 700, 5, 114, 116, -1 };
+	/* ftrace, sched, sched; zzz goes last */
+	static const int by_system2[] = { 5, 114, 116, 700, -1 };
+	struct tep_event **list;
+	struct tep_handle *tep;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_ID), by_id);
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_NAME), by_id);
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_SYSTEM), by_id);
+
+	list = tep_list_events_copy(tep, TEP_EVENT_SORT_NAME);
+	check_event_list(list, by_id);
+	free(list);
+
+	/* Events added later are listed too */
+	CU_TEST(tep_parse_event(tep, zzz_event_format,
+				strlen(zzz_event_format), "zzz") == 0);
+
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_SYSTEM),
+			 by_system2);
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_NAME), by_name2);
+	/* Asking again for the same order gives the same list */
+	CU_TEST(tep_list_events(tep, TEP_EVENT_SORT_NAME) ==
+		tep_list_events(tep, TEP_EVENT_SORT_NAME));
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_ID), by_id2);
+
+	/* The copies are new arrays, which the caller frees */
+	list = tep_list_events_copy(tep, TEP_EVENT_SORT_ID);
+	check_event_list(list, by_id2);
+	CU_TEST(list != tep_list_events(tep, TEP_EVENT_SORT_ID));
+	free(list);
+	list = tep_list_events_copy(tep, TEP_EVENT_SORT_NAME);
+	check_event_list(list, by_name2);
+	free(list);
+	list = tep_list_events_copy(tep, TEP_EVENT_SORT_SYSTEM);
+	check_event_list(list, by_system2);
+	free(list);
+
+	/* A copy does not change the library's list */
+	check_event_list(tep_list_events(tep, TEP_EVENT_SORT_ID), by_id2);
+	tep_free(tep);
+
+	CU_TEST(tep_list_events(NULL, TEP_EVENT_SORT_ID) == NULL);
+	CU_TEST(tep_list_events_copy(NULL, TEP_EVENT_SORT_ID) == NULL);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1055,4 +1136,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "log level", test_loglevel);
 	CU_add_test(suite, "get events", test_event_get);
 	CU_add_test(suite, "find events", test_event_find);
+	CU_add_test(suite, "list events", test_event_list);
 }
-- 
2.53.0

