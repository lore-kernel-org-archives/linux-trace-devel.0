Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=iJ5EZ9rMe6CrObAJdP77dNedWi6cxk0MHF08qUcVElBGRaBjmipBJ+VwUk4v6euYjaKS
	 kAuEJxu6MJBDNFKgt86shJ/izpJACpV9KDBbAx660RpFnSK6Te/fjQrBLBB0ID4OOo0iZ
	 VjPHDjcX9TkVuQE5vR/70DhKwh0cfFlplSjf4vOcrtb3IzH49hOGmnG2HakdSdCARU/3j
	 4hjnI98eh87uiC4lhXeoRkgPzWU95U52hZZ+DwU4YsXiTTUGli0h7KwMs902ktq0GHc+S
	 Op6UJrM4hW0e5EPZvRN6zqVOa5ZG7YArDYA0E0/FgDnFl9244PrRu4Wvvs5lx9gUEXQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=SYMyjl1ek3j5fO+iq4VCzZOQhg/H+kKnQF9xKw3gBQU=;
	b=Pdm8fuAnT/vwBqswmF+ejpEY2dcyBaaPHqTF0IIp7GJABzlA04Q8/aTVXSOWwCcKXAto
	 eBzY+wClqyU/I93GZlzo4LdYur9nWD/FtUfGobULNBGvMuw8ZVJgdMYOG4kkUyr0kUem9
	 jE0Xdjzfk8O5oPnP0LrRVfVeRDCXfoKnhfEn3naE2Sr70JlA7Qe7ODJ6Fh/ZkRpuCMlzv
	 dTsF/BfBhM1y3cuBreaDE43Iql+400EqBgGd+ZGvn3pI6NeQo5jZt4a9x1GlJZ5TNWh3d
	 bemdxhM8Y5m3eyYKbcSWtsSACsPcBMjqL/d9eBAzX2zLQiHv0sicU/zNSMty11NsPIQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id EE8BF606A33E
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id CE0EF1F00AE9;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hr5-0SlZ;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 15/85] libtraceevent utest: Add tests for tep_set_loglevel()
Date: Thu, 24 Dec 2026 16:30:07 -0500
Message-ID: <20261224213805.2312680-16-rostedt@goodmis.org>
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

Test that a library warning (from parsing a malformed kallsyms) is
printed to stderr when the log level is TEP_LOG_WARNING or above, and
not when it is TEP_LOG_ERROR or below. The level is set back to the
default, TEP_LOG_CRITICAL, at the end.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 75 ++++++++++++++++++++++++++++++++++++
 1 file changed, 75 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 555c66a470dd..59ef5e06d2d0 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -829,6 +829,80 @@ static void test_strerror(void)
 	tep_free(tep);
 }
 
+/* Run @func with stderr going to a file, and return what it printed */
+static char *capture_stderr(void (*func)(void *), void *data)
+{
+	char *buf = NULL;
+	size_t size = 0;
+	FILE *fp;
+	int save;
+	int fd;
+
+	fp = tmpfile();
+	if (!fp)
+		return NULL;
+	fflush(stderr);
+	save = dup(STDERR_FILENO);
+	dup2(fileno(fp), STDERR_FILENO);
+	func(data);
+	fflush(stderr);
+	dup2(save, STDERR_FILENO);
+	close(save);
+
+	fd = fileno(fp);
+	size = lseek(fd, 0, SEEK_END);
+	buf = calloc(1, size + 1);
+	if (buf && pread(fd, buf, size, 0) != (ssize_t)size) {
+		free(buf);
+		buf = NULL;
+	}
+	fclose(fp);
+	return buf;
+}
+
+/* Fails with the warning "Failed to parse kallsyms" */
+static void bad_kallsyms(void *data)
+{
+	struct tep_handle *tep = data;
+
+	errno = 0;
+	CU_TEST(tep_parse_kallsyms(tep, "nonsense\n") == -1);
+}
+
+static void test_loglevel(void)
+{
+	static const enum tep_loglevel quiet[] = {
+		TEP_LOG_NONE, TEP_LOG_CRITICAL, TEP_LOG_ERROR,
+	};
+	static const enum tep_loglevel loud[] = {
+		TEP_LOG_WARNING, TEP_LOG_INFO, TEP_LOG_DEBUG, TEP_LOG_ALL,
+	};
+	struct tep_handle *tep;
+	unsigned int i;
+	char *out;
+
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+
+	/* Warnings are printed at the warning level and above only */
+	for (i = 0; i < ARRAY_SIZE(quiet); i++) {
+		tep_set_loglevel(quiet[i]);
+		out = capture_stderr(bad_kallsyms, tep);
+		CU_TEST(out != NULL && strlen(out) == 0);
+		free(out);
+	}
+	for (i = 0; i < ARRAY_SIZE(loud); i++) {
+		tep_set_loglevel(loud[i]);
+		out = capture_stderr(bad_kallsyms, tep);
+		CU_TEST(out != NULL && strstr(out, "Failed to parse kallsyms"));
+		free(out);
+	}
+
+	/* Back to the default */
+	tep_set_loglevel(TEP_LOG_CRITICAL);
+	tep_free(tep);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -859,4 +933,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "host endianness", test_host_endian);
 	CU_add_test(suite, "read numbers", test_read_number);
 	CU_add_test(suite, "error strings", test_strerror);
+	CU_add_test(suite, "log level", test_loglevel);
 }
-- 
2.53.0

