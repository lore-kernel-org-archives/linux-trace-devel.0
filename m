Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=d98WcWYQI6lbVQfYPEEXEcn8wMakNlj5lYJDjqKsd7txVtDG5nmkGY5v8OV+BLw6RAKN
	 GU0LUUqzJoySZb5SKtjDlzTpV87yn6+kB7w2FKVidHah2Oa9pZG6rWS3iFPUFDhK+Vrh5
	 Q+4Xnl8BDTyQjOqZ8TXsV2UEkbRvRCv4YWD1cG+HfF8Bi3OT0j93jjDp7YZSDdMfednj4
	 8mRRSKgSNfTjW3+LAl9HEMgaamiVtLYcKCZfLGwTvjooCIt+RoamI9GI3o8KiaKsJGhFG
	 X/sbqtBfWg8eOGVz38JtHn5oP0Pv22zBptnayshQXyYwCpR0mWtTJnW5KT6UMjTycXQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=UvI/NLwK0FzDc2V25A0HTXhI0kzUzySHa0AWgkM3Xyo=;
	b=aeWcwTjAAx+MyDERsgLrvwwc1d09IyPTN0c4eOakgcDNqf02cySwFVLfv20ZeZDOTVRl
	 yqGFEBsvZyduGBpwQit4wke1/kY40xd3ox3Pmzxk5cYp/Xiw5Dwx9DMMywlHfMkWbhdiu
	 XRke0DkyES6e1l5qvuCJpEwu8J+cgqhZ3W8lt1MM7UH4c+slRf6G0CBl5QEwDN2axHcd0
	 2QUT4fs4xP6HZfAlJdO6+FeHcKQFNWCeln/ROOeJED18Kt0LJ7FBGvXBLALS/B6Ec2kei
	 3Zmxa6/3Y9I5WjYnHmFVulSUFOitHmcFDoplYXwnGmzuKdH4F6nopCEAUfs6p0hgTpg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 4680F606A698
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 3536B1F00AEE;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsF-2S5m;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 32/85] libtraceevent: Find print strings registered after the first lookup
Date: Thu, 24 Dec 2026 16:30:24 -0500
Message-ID: <20261224213805.2312680-33-rostedt@goodmis.org>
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

tep_register_print_string() has the same problem as
tep_register_function() had: the strings are added to a list, which
the first lookup of a string sorts into an array, but strings
registered after that are added to the list, which is no longer looked
at, while printk_count, the size of the array used by the lookups and
by tep_free(), is incremented. The new strings are never found, the
lookups search past the end of the array, and tep_free() frees
whatever pointers are past the end of it.

As for the functions, have the next lookup sort the strings registered
since the last one into the array, with the ones already in it.
printk_map_count is the number of strings in the array.

The unit test that registers print strings after a lookup crashes in
tep_free() ("free(): invalid pointer").

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse-local.h |  1 +
 src/event-parse.c       | 22 +++++++++++++---------
 2 files changed, 14 insertions(+), 9 deletions(-)

diff --git a/src/event-parse-local.h b/src/event-parse-local.h
index 233192b37268..45be491d9383 100644
--- a/src/event-parse-local.h
+++ b/src/event-parse-local.h
@@ -60,6 +60,7 @@ struct tep_handle {
 	struct printk_map *printk_map;
 	struct printk_list *printklist;
 	unsigned int printk_count;
+	unsigned int printk_map_count;
 
 	struct tep_event **events;
 	int nr_events;
diff --git a/src/event-parse.c b/src/event-parse.c
index 7d7e190e30a9..bc6e26a88ec2 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -1174,13 +1174,15 @@ static int printk_map_init(struct tep_handle *tep)
 	struct printk_map *printk_map;
 	int i;
 
-	printk_map = malloc(sizeof(*printk_map) * (tep->printk_count + 1));
+	printk_map = realloc(tep->printk_map,
+			     sizeof(*printk_map) * (tep->printk_count + 1));
 	if (!printk_map)
 		return -1;
+	tep->printk_map = printk_map;
 
 	printklist = tep->printklist;
 
-	i = 0;
+	i = tep->printk_map_count;
 	while (printklist) {
 		printk_map[i].printk = printklist->printk;
 		printk_map[i].addr = printklist->addr;
@@ -1192,7 +1194,7 @@ static int printk_map_init(struct tep_handle *tep)
 
 	qsort(printk_map, tep->printk_count, sizeof(*printk_map), printk_cmp);
 
-	tep->printk_map = printk_map;
+	tep->printk_map_count = tep->printk_count;
 	tep->printklist = NULL;
 
 	return 0;
@@ -1204,12 +1206,13 @@ find_printk(struct tep_handle *tep, unsigned long long addr)
 	struct printk_map *printk;
 	struct printk_map key;
 
-	if (!tep->printk_map && printk_map_init(tep))
+	/* Sort in the strings registered since the last lookup */
+	if ((!tep->printk_map || tep->printklist) && printk_map_init(tep))
 		return NULL;
 
 	key.addr = addr;
 
-	printk = bsearch(&key, tep->printk_map, tep->printk_count,
+	printk = bsearch(&key, tep->printk_map, tep->printk_map_count,
 			 sizeof(*tep->printk_map), printk_cmp);
 
 	return printk;
@@ -1251,6 +1254,7 @@ int tep_register_print_string(struct tep_handle *tep, const char *fmt,
 	if (strcmp(p, "\\n") == 0)
 		*p = 0;
 
+	/* The next lookup sorts it into printk_map */
 	tep->printklist = item;
 	tep->printk_count++;
 
@@ -1272,10 +1276,10 @@ void tep_print_printk(struct tep_handle *tep)
 {
 	int i;
 
-	if (!tep->printk_map)
-		printk_map_init(tep);
+	if ((!tep->printk_map || tep->printklist) && printk_map_init(tep))
+		return;
 
-	for (i = 0; i < (int)tep->printk_count; i++) {
+	for (i = 0; i < (int)tep->printk_map_count; i++) {
 		printf("%016llx %s\n",
 		       tep->printk_map[i].addr,
 		       tep->printk_map[i].printk);
@@ -9280,7 +9284,7 @@ void tep_free(struct tep_handle *tep)
 	}
 
 	if (tep->printk_map) {
-		for (i = 0; i < (int)tep->printk_count; i++)
+		for (i = 0; i < (int)tep->printk_map_count; i++)
 			free(tep->printk_map[i].printk);
 		free(tep->printk_map);
 	}
-- 
2.53.0

