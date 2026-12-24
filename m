Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=1D+375TjrNiZCo0bj6mmU4wXwi5rXF2OSA+22VjOzg390hyUumJz185aYlEWMh47O6eq
	 z+DMH8W2wBPBx/4dC91Sht6xKLFvlfPlr2CrFRQXuTAKn7SpHPLJ1vDTZ6iudB5NYLpge
	 avp6Gw7TX25zrobIDPC015+nX5jI3w3ikVvlOOvAg4rd7l8dZtWEZzQk1bqB6UHhto/iE
	 CcDc5NAsvClp95p29iXSnzNk2DM+rJ1miEaiu7IXYYQA/lGVOFHynSRzAmzJuiDveFEG0
	 MekaKdFARooH152bMpUBs9JYeVBotZvpBaCqNxBrJ8O7x0qYkps/CcpbpQHx2/2KfYA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=iH18jjNnGz0FL09yGo6aeP64wC/q56cgOfKncpdBGOM=;
	b=Ls2uvP6GDjz7TPyh3jxlZieQWtMbKOZWs1354kBX4cT3inl42IpjAQEv8hPwHH4AvqE+
	 UpV70czXuMaa30GRxlox/XnRaorIhpWUgihW0KHm/wvHt2vrp9csowvW+3zyHV8+xgpfH
	 0Vo97ur07H5hsSiMkPqSBcwhMhq9wQWLkrIkUR4dgKnscC8ogcZb3FMRQEqllQYFQHr/t
	 Ve9TBaZTL3rxKbUubbBiyguEmTkNvuewQb+Y0F51ZWusqpg56z/jhGUyTEPAJwPsjAzK4
	 WvVHbvfkuQe6IxHWYluzi8fMXpGjjyI7dFlgrk3oipyqt8uSDHeSl1HyJIUohZdOkXQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id CE687606A6A6
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id BF8AE1F008B4;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009htr-0VMe;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 52/85] libtraceevent utest: Add tests for the KVM plugin's function lookup
Date: Thu, 24 Dec 2026 16:30:44 -0500
Message-ID: <20261224213805.2312680-53-rostedt@goodmis.org>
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

Test tep_plugin_kvm_get_func() and tep_plugin_kvm_put_func() the way
the man page describes them: defined by the application (here the test
program, linked with -rdynamic) in place of the KVM plugin's weak
functions. With the plugins built with the library loaded, a kvm_entry
event (modeled on the kernel's, as there is no captured one) is printed
with the guest function name the application returns, with the offset
from the start address it gives back, and the returned name is passed
to tep_plugin_kvm_put_func(); for unknown addresses only the address is
printed. The test is skipped when the built plugins are not found.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-api-utest.c | 124 +++++++++++++++++++++++++++++++++++
 1 file changed, 124 insertions(+)

diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 32123b837387..a1b0e899c832 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -3383,6 +3383,129 @@ static void test_load_plugins(void)
 	restore_env("TRACEEVENT_PLUGIN_DIR", save_dir);
 }
 
+/* Modeled on the kernel's kvm_entry event (x86) */
+static const char kvm_entry_format[] =
+	"name: kvm_entry\n"
+	"ID: 980\n"
+	"format:\n"
+	"\tfield:unsigned short common_type;\toffset:0;\tsize:2;\tsigned:0;\n"
+	"\tfield:unsigned char common_flags;\toffset:2;\tsize:1;\tsigned:0;\n"
+	"\tfield:unsigned char common_preempt_count;\toffset:3;\tsize:1;\tsigned:0;\n"
+	"\tfield:int common_pid;\toffset:4;\tsize:4;\tsigned:1;\n"
+	"\n"
+	"\tfield:unsigned int vcpu_id;\toffset:8;\tsize:4;\tsigned:0;\n"
+	"\tfield:unsigned long rip;\toffset:16;\tsize:8;\tsigned:0;\n"
+	"\n"
+	"print fmt: \"vcpu %u, rip 0x%lx\", REC->vcpu_id, REC->rip\n";
+
+#define GUEST_FUNC_START	0xffffffff81000100ULL
+
+static const char *kvm_put_func_arg;
+static int kvm_get_func_calls;
+static bool kvm_known_func;
+
+/*
+ * Defined for the KVM plugin, in place of its weak functions: resolves
+ * guest addresses from GUEST_FUNC_START to 0xffff to "guest_func".
+ */
+const char *tep_plugin_kvm_get_func(struct tep_event *event,
+				    struct tep_record *record,
+				    unsigned long long *paddr)
+{
+	kvm_get_func_calls++;
+	if (!kvm_known_func || *paddr < GUEST_FUNC_START ||
+	    *paddr >= GUEST_FUNC_START + 0x10000)
+		return NULL;
+	*paddr = GUEST_FUNC_START;
+	return strdup("guest_func");
+}
+
+void tep_plugin_kvm_put_func(const char *func)
+{
+	kvm_put_func_arg = func;
+	free((char *)func);
+}
+
+static const char *print_kvm_entry(struct tep_handle *tep, struct trace_seq *s,
+				   unsigned long long rip)
+{
+	unsigned char data[24] = { 0xd4, 0x03 };	/* ID 980 */
+	struct tep_record record;
+
+	put_le32(data + 8, 1);		/* vcpu_id */
+	put_le64(data + 16, rip);
+	memset(&record, 0, sizeof(record));
+	record.data = data;
+	record.size = sizeof(data);
+	trace_seq_reset(s);
+	tep_print_event(tep, s, &record, "%s", TEP_PRINT_INFO);
+	trace_seq_terminate(s);
+	return s->buffer;
+}
+
+static void test_kvm_plugin(void)
+{
+	char *save_home = save_env("HOME");
+	char *save_dir = save_env("TRACEEVENT_PLUGIN_DIR");
+	struct tep_plugin_list *list;
+	char dir[PATH_MAX], path[PATH_MAX + 32];
+	struct tep_handle *tep;
+	struct trace_seq s;
+	struct stat st;
+
+	if (built_plugins_dir(dir, sizeof(dir)) < 0 ||
+	    snprintf(path, sizeof(path), "%s/plugin_kvm.so", dir) < 0 ||
+	    stat(path, &st) < 0) {
+		printf("[BUILT PLUGINS NOT FOUND] ...");
+		goto out_env;
+	}
+
+	trace_seq_init(&s);
+	tep = tep_alloc();
+	CU_TEST_FATAL(tep != NULL);
+	tep_set_file_bigendian(tep, TEP_LITTLE_ENDIAN);
+	tep_set_long_size(tep, 8);
+	CU_TEST(tep_parse_event(tep, kvm_entry_format, strlen(kvm_entry_format),
+				"kvm") == 0);
+	CU_TEST(strcmp(print_kvm_entry(tep, &s, GUEST_FUNC_START + 0x23),
+		       "vcpu 1, rip 0xffffffff81000123") == 0);
+
+	unsetenv("HOME");
+	unsetenv("TRACEEVENT_PLUGIN_DIR");
+	tep_set_flag(tep, TEP_DISABLE_SYS_PLUGINS);
+	CU_TEST(tep_add_plugin_path(tep, dir, TEP_PLUGIN_FIRST) == 0);
+	list = tep_load_plugins(tep);
+	CU_TEST_FATAL(list != NULL);
+
+	/* The function and the offset into it */
+	kvm_known_func = true;
+	kvm_get_func_calls = 0;
+	kvm_put_func_arg = NULL;
+	CU_TEST(strcmp(print_kvm_entry(tep, &s, GUEST_FUNC_START + 0x23),
+		       " vcpu 1 rip 0xffffffff81000123 guest_func+0x23") == 0);
+	CU_TEST(kvm_get_func_calls == 1);
+	CU_TEST(kvm_put_func_arg != NULL);
+
+	/* At the start of the function, no offset */
+	CU_TEST(strcmp(print_kvm_entry(tep, &s, GUEST_FUNC_START),
+		       " vcpu 1 rip 0xffffffff81000100 guest_func") == 0);
+
+	/* An address the application does not know */
+	kvm_put_func_arg = NULL;
+	CU_TEST(strcmp(print_kvm_entry(tep, &s, 0x1000),
+		       " vcpu 1 rip 0x1000") == 0);
+	CU_TEST(kvm_get_func_calls == 3);
+	CU_TEST(kvm_put_func_arg == NULL);
+	kvm_known_func = false;
+
+	tep_unload_plugins(list, tep);
+	tep_free(tep);
+	trace_seq_destroy(&s);
+ out_env:
+	restore_env("HOME", save_home);
+	restore_env("TRACEEVENT_PLUGIN_DIR", save_dir);
+}
+
 void test_traceevent_api(void)
 {
 	CU_pSuite suite;
@@ -3440,4 +3563,5 @@ void test_traceevent_api(void)
 	CU_add_test(suite, "plugin directories", test_plugin_hook);
 	CU_add_test(suite, "plugin options", test_plugin_options);
 	CU_add_test(suite, "loading plugins", test_load_plugins);
+	CU_add_test(suite, "KVM plugin functions", test_kvm_plugin);
 }
-- 
2.53.0

