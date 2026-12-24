Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=Tj6IyOYB5e+YXRwXHXYfXOec8xVf66y51LzErb6AetfBRTCgaxK7RQmHyrnC9MrxTCEM
	 4IPTOTLoUxM7fMLDQidVd2NlmLhkMItyPES9GX0kT2ORhMzmptlDWXz20yFp0JKywjLH1
	 37W6NDPXjj1YMJqnM3B5z0qEZTzsekdLqrpWaNrMLZQunAsDy2ZYPiyQxateB4t0JG+B6
	 Gz6XRmaD37LV6HXigRPVHnflhkftBDNNmyF6tFjwBiA2CEG1bY07tkUKQuCTavVZQ3DeH
	 EDuYq0OQ+lBX7f6xdt+bRjVLAnjOeGUo2S5LrosIo/ND73ZRza0oKzQ4iZyhDD3/xZg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=pfGj/0EEZ9mXXOiLoyxXLsSzYqfNT0Nht9cWtjJjRd0=;
	b=brOiRt/oOAsZZCN4f/H7WSL/wu6aM/lYC0eyHf/HBfa56SnNrA3PNmMj1Ytxjg/nKGCB
	 ZTNQjUgagYDBPCZUQTvinKMZ74bodPn0fT9VjHDekl3kVsN5p1upi67Czst06NhQcc24H
	 kkKxeoLQFI8lEfL1TOgsE35vA43YfYJbksVzh3djoY7Ig6NQ9IfhQixSNc+RjRAfsHZDD
	 584mH/vfFGy3JY/yzGFHTLKxq2v+M5WLVKdd4p7NzVceJpHalHFSU6nMSyjT/xfic5WsR
	 v+iw0PAubTahpwxWM4GdBS8YHadSy6r9MEvEew5oS8dScvbelB1cJFt6blNCOT4Hq7Q==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 3D564606A324
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 245181F00AED;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hs0-27IQ;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 29/85] libtraceevent utest: Add tests for the pid to comm mappings
Date: Thu, 24 Dec 2026 16:30:21 -0500
Message-ID: <20261224213805.2312680-30-rostedt@goodmis.org>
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

Test tep_register_comm(), tep_override_comm(), tep_is_pid_registered(),
tep_data_comm_from_pid(), tep_data_pid_from_comm() and tep_cmdline_pid()
with the captured saved_cmdlines: iterating over the pids of a comm
gives all of them ("init" has four) before and after the comms are
sorted by the first lookup, a pid that is registered again fails with
EEXIST while an override replaces its comm, new pids are added in
every position, and unknown pids give "<...>".

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 93 ++++++++++++++++++++++++++++++++++++
 1 file changed, 93 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 3c7094ebc38d..fad098b7d2da 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -1540,6 +1540,98 @@ static void test_record_parse(void)
 	tep_free(tep);
 }
 
+/* Collect the pids of @comm into @pids, at most @max, and return how many */
+static int pids_of_comm(struct tep_handle *tep, const char *comm,
+			int *pids, int max)
+{
+	struct tep_cmdline *cmdline = NULL;
+	int n = 0;
+
+	while (n < max) {
+		cmdline = tep_data_pid_from_comm(tep, comm, cmdline);
+		if (!cmdline)
+			break;
+		pids[n++] = tep_cmdline_pid(tep, cmdline);
+	}
+	return n;
+}
+
+static int cmp_int(const void *a, const void *b)
+{
+	return *(const int *)a - *(const int *)b;
+}
+
+static void check_init_pids(struct tep_handle *tep)
+{
+	int pids[8];
+	int n;
+
+	/* The pids of "init" in the captured saved_cmdlines */
+	n = pids_of_comm(tep, "init", pids, 8);
+	CU_TEST(n == 4);
+	if (n != 4)
+		return;
+	qsort(pids, n, sizeof(int), cmp_int);
+	CU_TEST(pids[0] == 1 && pids[1] == 62 && pids[2] == 63 && pids[3] == 64);
+
+	n = pids_of_comm(tep, "kworker/0:1", pids, 8);
+	CU_TEST(n == 1 && pids[0] == 12);
+	CU_TEST(pids_of_comm(tep, "kworker", pids, 8) == 0);
+}
+
+static void test_commands(void)
+{
+	struct tep_handle *tep;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(tep_parse_saved_cmdlines(tep, cap_saved_cmdlines) == 0);
+
+	/* Before and after the first lookup by pid sorts the comms */
+	check_init_pids(tep);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 16), "rcu_preempt") == 0);
+	check_init_pids(tep);
+
+	CU_TEST(tep_cmdline_pid(tep, NULL) == -1);
+
+	CU_TEST(tep_is_pid_registered(tep, 28));
+	CU_TEST(!tep_is_pid_registered(tep, 29));
+
+	/* A pid can only be registered once */
+	errno = 0;
+	CU_TEST(tep_register_comm(tep, "other", 28) == -1);
+	CU_TEST(errno == EEXIST);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 28), "pr/ttyS0") == 0);
+
+	/* But can be overridden */
+	CU_TEST(tep_override_comm(tep, "other", 28) == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 28), "other") == 0);
+
+	/* New pids, before, between and after the ones there */
+	CU_TEST(tep_register_comm(tep, "new1", 29) == 0);
+	CU_TEST(tep_override_comm(tep, "new2", 100) == 0);
+	CU_TEST(tep_register_comm(tep, "new3", 2) == 0);
+	CU_TEST(tep_is_pid_registered(tep, 29));
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 29), "new1") == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 100), "new2") == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 2), "new3") == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 28), "other") == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 63), "init") == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 30), "<...>") == 0);
+	check_init_pids(tep);
+	tep_free(tep);
+
+	/* A handle with no comms */
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	CU_TEST(!tep_is_pid_registered(tep, 1));
+	CU_TEST(tep_data_pid_from_comm(tep, "init", NULL) == NULL);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 1), "<...>") == 0);
+	CU_TEST(tep_register_comm(tep, "init", 1) == 0);
+	CU_TEST(strcmp(tep_data_comm_from_pid(tep, 1), "init") == 0);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -1580,4 +1672,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "read number fields", test_read_number_field);
 	CU_add_test(suite, "print fields", test_field_print);
 	CU_add_test(suite, "parse record common fields", test_record_parse);
+	CU_add_test(suite, "pid to comm mappings", test_commands);
 }
-- 
2.53.0

