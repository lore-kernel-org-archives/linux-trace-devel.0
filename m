Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=ytsQfedQkydrDu4Who/pcVtvnhKPbZi/MZgVa8aNf3uIOKS95pOgrNT/6241h7gx7BQf
	 yxcYThXStTMJF7MKOLGqJ8LTi13IhNFBKHvgrRavDW46Hb/xU3z55UaMNH/eqlRFPU8lE
	 h9e3eYfVhNepc1KzS7abpMTxML2SD2eoBzo3HeMD099evKKymbkhpqpuQaMfVdYJo+8Fw
	 ml3d/HKQ+TbLFx0OEky7LioSrpKioXvqM5z4j4HWFgRyYF+tbZchbOajHss1zHvT7v/aO
	 qmz0ke1O23wDNN3pC5uv8/mOOxjP7RboFjTlMR0NMuxPuekEQ3lJRjusR3Mjqb6Ffbg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=R6lOGiuSIdsK3kHiNukVIPHDg0uyrYe2mY8kZ1ut03E=;
	b=gb6OWs+T9IK3Aj+ocErBqgdfVuIHMnhDmJ/QlMWnNOdGMwzAkXrQ3dN7WGOf/epfrpu9
	 E5eCeNgTnto4ftYI+Gy0Z5aFZYI0bsjnDAVsGKYntr2Oytfe8VzxbnTYi6gZMbEgSf6jS
	 XU3RmxfNU6S7MUznOJRF0V2jhGusk5LPROJgmpEzf4juUP5Epe4wkYboKUQK1j5tjge/p
	 2KjCDdGcoohmA1N9qZdi2nYx5OY2ri+lvvALwgpRGd3Ahe9nep4z7/HyWEjqbFody+z50
	 h+tIXMrlMvTDL52m+QtYyUZhi9g9Yn/sXZhlWiimwf4T22WVgGwcVNAAuFgwcHy/ptQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2ADD9606A689
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id A65971F00936;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVj-00000009hql-41pG;
	Thu, 24 Dec 2026 16:38:07 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 10/85] libtraceevent utest: Add tests for the handle references and tep_kbuffer()
Date: Thu, 24 Dec 2026 16:30:02 -0500
Message-ID: <20261224213805.2312680-11-rostedt@goodmis.org>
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

Test tep_ref(), tep_unref() and tep_get_ref(): a new handle has one
reference, each tep_ref() adds one, tep_unref() and tep_free() drop one
and keep the handle and its content while references are left, and
tep_get_ref() of NULL is 0.

Test that tep_kbuffer() returns a kbuffer that reads the captured
sub-buffer (little endian, 8 byte longs) with a handle that has the
captured data loaded, and that it uses the size of the header page's
commit field when no long size is set.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 101 +++++++++++++++++++++++++++++++++++
 1 file changed, 101 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index ae7ca1ed95ac..d0b9d7624544 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -59,6 +59,40 @@ static const unsigned char *cap_data(int i)
 	return cap_subbuf + cap_events[i].offset + 4;
 }
 
+/*
+ * A tep handle with the captured header page, event formats,
+ * saved_cmdlines, printk_formats and kallsyms loaded.
+ */
+static struct tep_handle *cap_tep_alloc(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	if (!tep)
+		return NULL;
+
+	/* The captured data is little endian, whatever the host is */
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	tep_set_long_size(tep, CAP_LONG_SIZE);
+	tep_set_page_size(tep, CAP_SUBBUF_SIZE);
+
+	if (tep_parse_header_page(tep, (char *)cap_header_page,
+				  strlen(cap_header_page), CAP_LONG_SIZE) ||
+	    tep_parse_event(tep, cap_print_format, strlen(cap_print_format),
+			    "ftrace") ||
+	    tep_parse_event(tep, cap_sched_switch_format,
+			    strlen(cap_sched_switch_format), "sched") ||
+	    tep_parse_event(tep, cap_sched_wakeup_format,
+			    strlen(cap_sched_wakeup_format), "sched") ||
+	    tep_parse_saved_cmdlines(tep, cap_saved_cmdlines) ||
+	    tep_parse_printk_formats(tep, cap_printk_formats) ||
+	    tep_parse_kallsyms(tep, cap_kallsyms)) {
+		tep_free(tep);
+		return NULL;
+	}
+	return tep;
+}
+
 /* Print @fmt of the captured event @i into @s, and terminate it */
 static const char *cap_print(struct tep_handle *tep, struct trace_seq *s,
 			     int i, const char *fmt)
@@ -591,6 +625,71 @@ static void test_flags(void)
 	CU_TEST(!tep_test_flag(NULL, TEP_NSEC_OUTPUT));
 }
 
+static void test_handle_ref(void)
+{
+	struct tep_handle *tep;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_get_ref(tep) == 1);
+
+	tep_ref(tep);
+	CU_TEST(tep_get_ref(tep) == 2);
+	tep_ref(tep);
+	CU_TEST(tep_get_ref(tep) == 3);
+
+	/* Dropping a reference that is not the last keeps the handle */
+	tep_unref(tep);
+	CU_TEST(tep_get_ref(tep) == 2);
+	tep_free(tep);
+	CU_TEST(tep_get_ref(tep) == 1);
+	CU_TEST(tep_find_event(tep, CAP_SCHED_SWITCH_ID) != NULL);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 12), "kworker/0:1") == 0);
+
+	/* The last one frees it */
+	tep_unref(tep);
+
+	CU_TEST(tep_get_ref(NULL) == 0);
+}
+
+static void test_tep_kbuffer(void)
+{
+	unsigned long long ts;
+	struct kbuffer *kbuf;
+	struct tep_handle *tep;
+	void *data;
+
+	tep = cap_tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* A kbuffer for the captured data (little endian, 8 byte longs) */
+	kbuf = tep_kbuffer(tep);
+	CU_TEST_FATAL(kbuf != NULL);
+	CU_TEST(kbuffer_load_subbuffer(kbuf, (void *)cap_subbuf) == 0);
+	data = kbuffer_read_event(kbuf, &ts);
+	CU_TEST(data == cap_data(0));
+	CU_TEST(ts == cap_events[0].ts);
+	kbuffer_free(kbuf);
+	tep_free(tep);
+
+	/* Without a long size, the size of the header page's commit is used */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	CU_TEST(tep_parse_header_page(tep, (char *)cap_header_page,
+				      strlen(cap_header_page),
+				      CAP_LONG_SIZE) == 0);
+	CU_TEST(tep_get_long_size(tep) == 0);
+	kbuf = tep_kbuffer(tep);
+	CU_TEST_FATAL(kbuf != NULL);
+	CU_TEST(kbuffer_load_subbuffer(kbuf, (void *)cap_subbuf) == 0);
+	data = kbuffer_read_event(kbuf, &ts);
+	CU_TEST(data == cap_data(0));
+	CU_TEST(ts == cap_events[0].ts);
+	kbuffer_free(kbuf);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -615,4 +714,6 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "long size", test_long_size);
 	CU_add_test(suite, "number of CPUs", test_cpus);
 	CU_add_test(suite, "handle flags", test_flags);
+	CU_add_test(suite, "handle references", test_handle_ref);
+	CU_add_test(suite, "kbuffer of a handle", test_tep_kbuffer);
 }
-- 
2.53.0

