Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=PcgNq0zQK3rzrogwebgNJWNmUdBE3WTrXwvy+jgb8R1l1pK5UWs/p0fTvsDkp+4jCbO0
	 Dy33Mc6QocMT7dN/7TgCg52ur948X6MM0OZbu6ntBWTM83eP6RWFJuQIIjviYMql2aXt3
	 rhxfv1e4jnZkdQXZL/d6V1ZQ3xIguJwAsSFm2r/8CLtxVHS+S83ON7VtQnBMiWL3KEUni
	 J7ydLi/q78CPIIdseqXSuL9AmuzwZCvjKvqmOv6BJ/DVECLA9iMR+VL6alMgoWV2npcy+
	 ig9pbHW7fbS38/piJr2XfrZ3MoFGrFi7kbnC7Kk6x2SSv0BI5+vUkc5s32vpozOg+FQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=3HZxeREgc4SHehiniwfKbcSy0DDPgxhjXG7JHQRmFH4=;
	b=0E+I+R+orHG4RpRXv1EdntItnJ0utnaDrAqtP5GscOq5mJ78gmdl5Tlr5ncXqeUJDaMV
	 eB0lQICYTV1bEvm60NDSkuL73duHzDYhWOQoN5wEw1eb7FK1vgK4e+f7pkKANPLo5Dned
	 E9NLUHPFlX/30YXVM9i/AWpVI0uP0LtnXfwfPOl2G08pmBYRunOSJTsIGGaJcvRsZE6MV
	 /1u3YmfX6irIOkHedjFLHyE3j5MosPDgWsyUk9WWouof13G8FejCuVtRwoXIS9kXAF3tx
	 stXEMfF/sti/IQK6EYPF3P4OnmWUJJRIYj9UG/VkFv8KnrVhYal5GTDVKzkFKIlAwjA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 4279C606A692
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 32A721F00AEA;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hs9-2LBM;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 31/85] libtraceevent: Find functions registered after the first function lookup
Date: Thu, 24 Dec 2026 16:30:23 -0500
Message-ID: <20261224213805.2312680-32-rostedt@goodmis.org>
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

tep_register_function() adds the function to a list, which the first
lookup of a function (tep_find_function(), printing "%pS", ...) sorts
into an array. Functions registered after that are added to the list,
which is no longer looked at, but are counted in func_count, which is
the size of the array used by the lookups and by tep_free(). So the
new functions are never found, the lookups search past the end of the
array, and tep_free() frees whatever pointers are past the end of the
array.

Have the next lookup sort the functions registered since the last one
into the array, with the ones already in it. Many functions registered
after a lookup, as a kallsyms loaded then, thus cost one sort, and not
one per function. func_map_count is the number of functions in the
array, which tep_free() and the lookups use, as func_count also counts
the ones still in the list. A lookup that cannot allocate the larger
array finds nothing, instead of searching an array that does not have
func_count entries. test_for_symbol(), which looks up a symbol of a
print format by its name, searches the array and then the list.

The unit test that registers a function after a lookup does not find it
(tep_find_function() returns NULL).

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse-local.h |  1 +
 src/event-parse.c       | 65 ++++++++++++++++++++++++-----------------
 2 files changed, 39 insertions(+), 27 deletions(-)

diff --git a/src/event-parse-local.h b/src/event-parse-local.h
index d3d6ef402476..233192b37268 100644
--- a/src/event-parse-local.h
+++ b/src/event-parse-local.h
@@ -47,6 +47,7 @@ struct tep_handle {
 	struct func_resolver *func_resolver;
 	struct func_list *funclist;
 	unsigned int func_count;
+	unsigned int func_map_count;
 	unsigned long long func_offset;
 	unsigned long long mod_addr;
 	unsigned long long _text_addr;
diff --git a/src/event-parse.c b/src/event-parse.c
index f23c233f6ea7..7d7e190e30a9 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -495,20 +495,25 @@ static int func_bcmp(const void *a, const void *b)
 	return 1;
 }
 
+/*
+ * Sort the functions registered since the last lookup into func_map, with
+ * the ones already in it.
+ */
 static int func_map_init(struct tep_handle *tep)
 {
 	struct func_list *funclist;
 	struct func_list *item;
 	struct func_map *func_map;
-	int i;
+	unsigned int i;
 
-	func_map = malloc(sizeof(*func_map) * (tep->func_count + 1));
+	func_map = realloc(tep->func_map, sizeof(*func_map) * (tep->func_count + 1));
 	if (!func_map)
 		return -1;
+	tep->func_map = func_map;
 
 	funclist = tep->funclist;
 
-	i = 0;
+	i = tep->func_map_count;
 	while (funclist) {
 		func_map[i].func = funclist->func;
 		func_map[i].addr = funclist->addr;
@@ -528,12 +533,20 @@ static int func_map_init(struct tep_handle *tep)
 	func_map[tep->func_count].addr = 0;
 	func_map[tep->func_count].mod = NULL;
 
-	tep->func_map = func_map;
+	tep->func_map_count = tep->func_count;
 	tep->funclist = NULL;
 
 	return 0;
 }
 
+/* Make func_map have all the registered functions */
+static int func_map_update(struct tep_handle *tep)
+{
+	if (tep->func_map && !tep->funclist)
+		return 0;
+	return func_map_init(tep);
+}
+
 static int cmp_mod_addrs(const void *A, const void *B)
 {
 	const struct tep_mod_addr *a = A;
@@ -580,12 +593,12 @@ __find_func(struct tep_handle *tep, unsigned long long addr)
 
 	addr += mod_addr_offset(tep, addr);
 
-	if (!tep->func_map)
-		func_map_init(tep);
+	if (func_map_update(tep))
+		return NULL;
 
 	key.addr = addr;
 
-	func = bsearch(&key, tep->func_map, tep->func_count,
+	func = bsearch(&key, tep->func_map, tep->func_map_count,
 		       sizeof(*tep->func_map), func_bcmp);
 
 	return func;
@@ -795,6 +808,7 @@ int tep_register_function(struct tep_handle *tep, char *func,
 		set_func_offset(tep);
 	}
 
+	/* The next lookup sorts it into func_map */
 	tep->funclist = item;
 	tep->func_count++;
 
@@ -1115,10 +1129,10 @@ void tep_print_funcs(struct tep_handle *tep)
 {
 	int i;
 
-	if (!tep->func_map)
-		func_map_init(tep);
+	if (func_map_update(tep))
+		return;
 
-	for (i = 0; i < (int)tep->func_count; i++) {
+	for (i = 0; i < (int)tep->func_map_count; i++) {
 		printf("%016llx %s",
 		       tep->func_map[i].addr,
 		       tep->func_map[i].func);
@@ -4618,25 +4632,22 @@ static unsigned long long test_for_symbol(struct tep_handle *tep,
 	if (isdigit(arg->atom.atom[0]))
 		return 0;
 
-	/* Linear search but only happens once (see after the loop) */
-	for (i = 0; i < (int)tep->func_count; i++) {
-		unsigned long long addr;
-		const char *name;
-
-		if (tep->func_map) {
-			addr = tep->func_map[i].addr;
-			name = tep->func_map[i].func;
-		} else if (item) {
-			addr = item->addr;
-			name = item->func;
-			item = item->next;
-		} else
+	/*
+	 * Linear search but only happens once (see after the loop): the
+	 * sorted functions, then the ones registered since the last lookup.
+	 */
+	for (i = 0; tep->func_map && i < (int)tep->func_map_count; i++) {
+		if (strcmp(arg->atom.atom, tep->func_map[i].func) == 0) {
+			val = tep->func_map[i].addr;
+			*found = true;
 			break;
+		}
+	}
 
-		if (strcmp(arg->atom.atom, name) == 0) {
-			val = addr;
+	for (; !*found && item; item = item->next) {
+		if (strcmp(arg->atom.atom, item->func) == 0) {
+			val = item->addr;
 			*found = true;
-			break;
 		}
 	}
 
@@ -9244,7 +9255,7 @@ void tep_free(struct tep_handle *tep)
 	}
 
 	if (tep->func_map) {
-		for (i = 0; i < (int)tep->func_count; i++) {
+		for (i = 0; i < (int)tep->func_map_count; i++) {
 			free(tep->func_map[i].func);
 			free(tep->func_map[i].mod);
 		}
-- 
2.53.0

