Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=l/u7jED07+lWqlBPc05Fbyf02CWHUzV7Y+klWXRyz2no31Ue0a/EDTsvPa160FVfue9P
	 2mo2Vtv0Op4ZQAy7HLTrhMfJkhR8bup6C/jQbF90Ajg+xJK10a+SNPlr2Di4J7bG91bqO
	 kY4wOHiIqzVQmESt1E/9CpaXhvbi6mPmCzUixnHrMKSm1NXUEibOdYLFSD5OeZYAgRwwz
	 OK/KVMs3WFOOY6RtB7Je2j5UYGUFJEaOVWmrsio+Iwx1TwzBxr8+O0cI4Cz1Ek1B2UX2n
	 a5L+ugItR6NWG4TJg2gu2r1MIiFV1tJOJRc8fh9CnH+yAques5tAJ8cApp5NGqkeDnA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=a3Zwc9eBKA2gUKYWsrU0/Dht5ft0zqPhmXDNK+vMv00=;
	b=r9rH4T0w2TQ6i+6JZgMWGstM4fUOPzK5PZ6uV+HxIpZ3gOm7W4NUsEDSdPDqMLrEByYz
	 0L2jJfnLQiMwLWpU2L/PveYuDsAvJNg0sxa+o7PwXSRB8rm+4IXYg4OcXQ8HLOnvQckZ9
	 bfPAAYnmyCrzU/uxRcXM3zG2FQzATU37TfFplr/Ky6/qVt73qGo5qe+omstv/qd25EW2b
	 mrhtyp7KhKJHwlvwYG5QrgYhN8F5H2+gxIjthdgXCm7ty7JC7vfb5fsJ7NqNgGvqGnqD5
	 SkQLNhX0Pf+jL5Xf9GtGCxDit8qW1wkLWtVpWf/YJfiw94Yp92KFdBkLFAhSr5dN/Zg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 40FF9606A6B2
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 229471F00AFB;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huo-1pbI;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 64/85] libtraceevent: Load the last boot info only once, and free reloaded modules
Date: Thu, 24 Dec 2026 16:30:56 -0500
Message-ID: <20261224213805.2312680-65-rostedt@goodmis.org>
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

tep_parse_last_boot_info() and tep_load_modules() store what they parse
in tep->mod_addrs and tep->proc_mods, overwriting the pointers. Calling
either a second time on the same handle leaks the array of the first
call and its module names.

For the modules, free the earlier array, with its names, before storing
the new one. tep_load_modules() then replaces proc_mods with the current
addresses, and set_func_mods() applies the offsets of the last boot info
to them, so the modules can be loaded again.

The last boot info cannot simply be replaced. When both are loaded,
set_func_mods() turns each address in proc_mods into the offset of its
module between the two boots, by subtracting the module's last boot
address from it in place, and sets tep->mod_addr, the lowest last boot
module address, if it is not set yet. Parsing a last boot info again
would go wrong:

 - Its addresses are subtracted again from offsets already in
   proc_mods, so module addresses no longer map to their functions,
   even when the same info is parsed again.

 - tep->mod_addr keeps the value of the first last boot info.

 - A last boot info without a [kernel] line keeps the kernel offset of
   the one before.

A tep handle is for the trace data of one boot, so loading the info of
a second boot into it makes no sense. Fail a call when the last boot
info is already loaded, with errno set to EBUSY, and keep the info that
was loaded. A last_boot_info of the current boot ("# Current") holds no
offsets and does not count as loaded, nor does a parse that failed.

Document both in the man page. The unit tests check that a second last
boot info fails with EBUSY and the first stays in use, and that the
modules can be loaded again, in both orders of the first load. Under
valgrind, the suite reported the earlier modules array as definitely
lost before this change, and not after it.

Fixes: 31fc91bf7f56 ("libtraceevent: Add tep_parse_last_boot_info()")
Fixes: 6a3a8155848f ("libtraceevent: Add tep_load_modules() API")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-parse-files.txt |  9 ++++--
 src/event-parse.c                           | 13 +++++++-
 utest/traceevent-api-utest.c                | 36 +++++++++++++++++++++
 3 files changed, 55 insertions(+), 3 deletions(-)

diff --git a/Documentation/libtraceevent-parse-files.txt b/Documentation/libtraceevent-parse-files.txt
index b1dd36f68bc2..68c1af537be0 100644
--- a/Documentation/libtraceevent-parse-files.txt
+++ b/Documentation/libtraceevent-parse-files.txt
@@ -50,6 +50,9 @@ this information to base the function offsets in the binary buffer to match
 the function offsets in the kallsyms (loaded by *tep_parse_kallsyms()*)
 into the _tep_ handler. The _lbi_ is a nul terminated string that contains
 the content of the last_boot_info file from the persistent ring buffer instance.
+The last boot info can be loaded only once into a _tep_ handler: once it has
+been loaded, further calls fail. A last_boot_info of the current boot (that
+starts with "# Current") holds no offsets, and does not count as loaded.
 
 *tep_load_modules()* loads the contents of the file /proc/modules into the _tep_
 handler. This will be used to match the modules found in the last_boot_info (loaded
@@ -58,6 +61,7 @@ in a persistent ring buffer that matches the address of a module from the previo
 boot to a module address found in _modules_. The _modules_ parameter does not need
 to be nul terminated, but _size_ is used to denote the size of the _modules_ string.
 This function is useless if *tep_parse_last_boot_info()* isnt used.
+It can be called again, and replaces the modules loaded before.
 
 RETURN VALUE
 ------------
@@ -70,8 +74,9 @@ in case of an error.
 The *tep_parse_kallsyms*() function returns 0 in case of success, or -1
 in case of an error.
 
-The *tep_parse_last_boot_info*() function retuns 0 in case of success, or -1
-in case of error.
+The *tep_parse_last_boot_info*() function returns 0 in case of success, or -1
+in case of error. If the last boot info was already loaded into _tep_, it
+returns -1 with errno set to EBUSY.
 
 The *tep_load_modules*() function returns 0 in case of success, or -1
 in case of error.
diff --git a/src/event-parse.c b/src/event-parse.c
index 3c0f5b3e88c0..1744fb840e94 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -888,7 +888,10 @@ static void set_func_mods(struct tep_handle *tep)
  * By passing in the contents of this file, it will be used to modify
  * the kallsyms addresses used for finding functions.
  *
- * Returns 0 on success, and -1 on error.
+ * The last boot info can be loaded only once into a @tep handle.
+ *
+ * Returns 0 on success, and -1 on error, with errno set to EBUSY if
+ * the last boot info was already loaded.
  */
 int tep_parse_last_boot_info(struct tep_handle *tep, const char *lbi)
 {
@@ -906,6 +909,12 @@ int tep_parse_last_boot_info(struct tep_handle *tep, const char *lbi)
 	if (!lbi)
 		return -1;
 
+	/* The offsets of one last boot only make sense for a handle */
+	if (tep->mod_addrs) {
+		errno = EBUSY;
+		return -1;
+	}
+
 	/* The current buffer has no offset changes */
 	if (strncmp(lbi, "# Current", 9) == 0)
 		return 0;
@@ -1027,6 +1036,8 @@ int tep_load_modules(struct tep_handle *tep, char *modules, size_t size)
 
 	qsort(mods, a, sizeof(*mods), cmp_mods);
 
+	/* Replace the modules of an earlier call */
+	free_mod_addrs(tep->proc_mods, tep->nr_proc_mods);
 	tep->nr_proc_mods = a;
 	tep->proc_mods = mods;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 1359f1c1f19b..5b1dbdb900f8 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -466,6 +466,15 @@ static void test_parse_printk_formats(void)
 #define OLD_MOD			0xffffffffc0100000ULL
 #define CUR_MOD			0xffffffffc0200000ULL
 
+/* Is @addr in the function @name? */
+static bool func_is(struct tep_handle *tep, unsigned long long addr,
+		    const char *name)
+{
+	const char *func = tep_find_function(tep, addr);
+
+	return func && strcmp(func, name) == 0;
+}
+
 static void test_parse_last_boot_info(void)
 {
 	struct tep_handle *tep;
@@ -492,6 +501,12 @@ static void test_parse_last_boot_info(void)
 		       "entry_SYSCALL_64") == 0);
 	CU_TEST(strcmp(tep_find_function(tep, OLD_TEXT + 0x1030),
 		       "asm_exc_divide_error") == 0);
+
+	/* Only one last boot info can be loaded */
+	errno = 0;
+	CU_TEST(tep_parse_last_boot_info(tep, "ffffffff82000000\t[kernel]\n") == -1);
+	CU_TEST(errno == EBUSY);
+	CU_TEST(func_is(tep, OLD_TEXT + 0x85, "entry_SYSCALL_64"));
 	tep_free(tep);
 }
 
@@ -543,6 +558,25 @@ static void test_load_modules(void)
 		tep_free(tep);
 	}
 
+	for (i = 0; i < 2; i++) {
+		tep = boot_mods_tep(i);
+		CU_TEST_FATAL(tep != NULL);
+		/* The last boot info is loaded only once */
+		errno = 0;
+		CU_TEST(tep_parse_last_boot_info(tep,
+				"ffffffff82000000\t[kernel]\n"
+				"ffffffffc0500000\tmymod\n") == -1);
+		CU_TEST(errno == EBUSY);
+		CU_TEST(func_is(tep, OLD_MOD + 0x1010, "mod_func"));
+		CU_TEST(func_is(tep, OLD_TEXT + 0x85, "entry_SYSCALL_64"));
+		/* The modules can be loaded again */
+		CU_TEST(tep_load_modules(tep, proc_modules,
+					 strlen(proc_modules)) == 0);
+		CU_TEST(func_is(tep, OLD_MOD + 0x1010, "mod_func"));
+		CU_TEST(func_is(tep, OLD_TEXT + 0x85, "entry_SYSCALL_64"));
+		tep_free(tep);
+	}
+
 	tep = tep_alloc();
 	CU_TEST_FATAL(tep != NULL);
 	CU_TEST(tep_load_modules(tep, NULL, 0) == -1);
@@ -550,6 +584,8 @@ static void test_load_modules(void)
 	/* The string does not need to be nul terminated */
 	CU_TEST(tep_load_modules(tep, proc_modules,
 				 strchr(proc_modules, '\n') - proc_modules) == 0);
+	/* Loading again replaces the modules */
+	CU_TEST(tep_load_modules(tep, proc_modules, strlen(proc_modules)) == 0);
 	tep_free(tep);
 }
 
-- 
2.53.0

