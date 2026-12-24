Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=ypRpYdzf8VbXBYP9hwNu6ZEx6HeGMUXb560Xv91aq+kFayxXlyBvLfoXwo26izKVo//F
	 HN8zDDhs7FD5HiCifaBAu/vUqua8dCBj1oNFlJqMWm5Vvp12eibomMjTkJDerjGqj6U4V
	 zLHB73DsQrHpsWJ6jEaF25BemIuE6cUv50CMydTD+YGDSgnEFh4h5zsIoztAWIgh1xlAA
	 sa3b0F4w4kM3ZYyTWVoCVd7L/1pZbKvEX6QyF0grZkVFwmKB2ll3N19CDMT43aantTV9F
	 E6BgNJrYKEhdL4AEPTd4bHHJFosr6FCbqMOW1CtK+FIfAL7NVSCx/1YaAAzTBUJ/EQQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=NVIrmjcshzLjnrwioYTaqya1DFFdsUWN8xX8YjcBc8c=;
	b=AI+fvUKMl6jBndTxTDmCTluMwGvfS6Dt0fKAh7UBdJcYhpnnPsKorHsG+yuZk8SAmLBs
	 SSAHuDJKPyvZwzErbyBbMV12XgYcNNPAtL4LGhM8WHQW+QB2EfBkYeCFp7f+8LkfiWIY7
	 H8yiZr2kiV8z+aeRhnjPAhHg1PRoHWPbs758UNm3/mOYG5wdTBMKE6adt6OL6+3BSvNUK
	 ZY1spzX0yWdeN5yjqWN2g+OWu9DtCa3BY7caSpRHoRWUsdYViIv9sDe24i1+A0qZ194GO
	 r1nqSrjib9bW8Sv5hCRElWHbadlgtHEcjYp9Fjx4nUgXDz8yFqmPjZmhqQgP8ojSgUg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id F3B1E606A6AB
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id E60171F00AF0;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huK-1AnP;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 58/85] libtraceevent: Free the module names of the last boot info and modules
Date: Thu, 24 Dec 2026 16:30:50 -0500
Message-ID: <20261224213805.2312680-59-rostedt@goodmis.org>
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

tep_parse_last_boot_info() and tep_load_modules() read each line's
module name with sscanf("%ms"), which allocates it, and keep it in the
.mod of tep->mod_addrs and tep->proc_mods. tep_free() frees the two
arrays but not the names in them, so every module name of the last boot
info and of /proc/modules leaks.

The error paths of both parsers leak in the same way: a line that fails
to parse frees the array, but not the names of the lines before it, nor
a name sscanf() allocated for the failing line itself.

Add free_mod_addrs() to free an array with its names, and use it in
tep_free() and on the error paths. Start the line count at 0, so the
error path of a failed allocation sees no names to free.

With a malloc that counts live allocations, a handle with two modules
in each leaked 4 allocations after tep_free(), and failed parses of the
two leaked 3. Both are 0 now.

Fixes: 31fc91bf7f56 ("libtraceevent: Add tep_parse_last_boot_info()")
Fixes: 6a3a8155848f ("libtraceevent: Add tep_load_modules() API")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c | 43 +++++++++++++++++++++++++++----------------
 1 file changed, 27 insertions(+), 16 deletions(-)

diff --git a/src/event-parse.c b/src/event-parse.c
index d0591fbbf53c..3c0f5b3e88c0 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -834,6 +834,19 @@ static int cmp_addrs(const void *A, const void *B)
 	return a->addr > b->addr;
 }
 
+/* Free @nr module addresses of @addrs, with their module names */
+static void free_mod_addrs(struct tep_mod_addr *addrs, int nr)
+{
+	int i;
+
+	if (!addrs)
+		return;
+
+	for (i = 0; i < nr; i++)
+		free(addrs[i].mod);
+	free(addrs);
+}
+
 static void update_mod(struct tep_handle *tep, const struct tep_mod_addr *key)
 {
 	struct tep_mod_addr *addr;
@@ -887,7 +900,7 @@ int tep_parse_last_boot_info(struct tep_handle *tep, const char *lbi)
 	char *mod;
 	int lines;
 	char *p;
-	int a;
+	int a = 0;
 	int ret = -1;
 
 	if (!lbi)
@@ -915,11 +928,10 @@ int tep_parse_last_boot_info(struct tep_handle *tep, const char *lbi)
 		mod = NULL;
 		errno = 0;
 		n = sscanf(line, "%16llx %ms", &addr, &mod);
-		if (errno)
-			goto out;
-
-		if (n != 2) {
-			tep_warning("Failed to parse last_boot_info");
+		if (errno || n != 2) {
+			if (!errno)
+				tep_warning("Failed to parse last_boot_info");
+			free(mod);
 			goto out;
 		}
 
@@ -946,7 +958,7 @@ int tep_parse_last_boot_info(struct tep_handle *tep, const char *lbi)
 
  out:
 	free(copy);
-	free(addrs);
+	free_mod_addrs(addrs, a);
 	return ret;
 }
 
@@ -973,7 +985,7 @@ int tep_load_modules(struct tep_handle *tep, char *modules, size_t size)
 	char *mod;
 	int lines;
 	char *p;
-	int a;
+	int a = 0;
 	int ret = -1;
 
 	if (!modules)
@@ -999,11 +1011,10 @@ int tep_load_modules(struct tep_handle *tep, char *modules, size_t size)
 		mod = NULL;
 		errno = 0;
 		n = sscanf(line, "%ms %*s %*s %*s %*s %18llx", &mod, &addr);
-		if (errno)
-			goto out;
-
-		if (n != 2) {
-			tep_warning("Failed to parse /proc/modules");
+		if (errno || n != 2) {
+			if (!errno)
+				tep_warning("Failed to parse /proc/modules");
+			free(mod);
 			goto out;
 		}
 
@@ -1027,7 +1038,7 @@ int tep_load_modules(struct tep_handle *tep, char *modules, size_t size)
 
  out:
 	free(copy);
-	free(mods);
+	free_mod_addrs(mods, a);
 	return ret;
 }
 
@@ -9276,8 +9287,8 @@ void tep_free(struct tep_handle *tep)
 		funclist = funcnext;
 	}
 
-	free(tep->mod_addrs);
-	free(tep->proc_mods);
+	free_mod_addrs(tep->mod_addrs, tep->nr_mod_addrs);
+	free_mod_addrs(tep->proc_mods, tep->nr_proc_mods);
 
 	while (tep->func_handlers) {
 		func_handler = tep->func_handlers;
-- 
2.53.0

