Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=P/bvnEDdmrcaMCFBYnxvqZtzU08Gd/s6ZvJcgRXSxstqvSUHpTH5gmg4D576t7YIx8B0
	 GCwAI4EW/6kjbvtiNDNjhMQGhoKszn4mt5cEPnVj/wqgp9G5ZV39BwoqEfWkb1ahO1TtY
	 0sDVvgTUrLNEL5KG0SZBHhdHQDoPCcanxDy9rHKp3PhMkoLK4e+glEwPqoWUTeYQRtN2D
	 lzbpxVBmPvKte3tKCJ7FPmr6qAnGRW+MmYz+pd7qmoLRJz7Zr9NrmXkJS2IJ62JfOpzk7
	 9wwb6R+1jhvYREdTDuW8BimIF7UCQEUHNA88RgTgxHrbQlCkWaxumPefZ16pK9VmizQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=UfQWvBqnuurNMhtpNB4nx6kD8MDmTjRv7RzMnd0+qZk=;
	b=2Da1t0pjLryheQiEpw2wLKlZL0pYwgvatDh7UgbT+9g5LoazeTs//iFC7Dxv8NWBsDIU
	 QyFXOb0U0PjpI5qK3LteuAlUShrVIxnZh+K5M5WRzJzT3ufJdn/MP5YSRlfUqGXchyFUZ
	 /xz5cSbOVS1Y14eTjDHfrzOOeLWoA20DT11V23T5gBArO6V8FTsOt8EcU0pdrZm8ws02p
	 yu4LpkkV78A9a4+mGV3InvxEiDoVZtateemZwB3fC5h04etG5TdKGL+7IXCtwyLwxY0vZ
	 j7kWH2RPHuSmJxMNLvUQt/2Muh5tqT5RCWT9KIDvFYIZ+xbXMeyy3rQj26TlBed9MWQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 553ED606A69A
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 45BB01F000E4;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsL-2YPD;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 33/85] libtraceevent: Fix out of bounds access on short print strings
Date: Thu, 24 Dec 2026 16:30:25 -0500
Message-ID: <20261224213805.2312680-34-rostedt@goodmis.org>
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

tep_register_print_string() strips a trailing quote, and then a "\n"
before it, from the string. But it does not check the length of the
string: for an empty string it reads (and if it is a quote, clears)
the byte before the string's buffer, and for strings shorter than two
characters after the quote, it compares from before the start of the
buffer when looking for "\n".

Only look at the bytes that are in the string, and only look for "\n"
when a quote was stripped, as before (without a quote, the old code
compared the last three characters with the two of "\n", which never
matched).

This was found by reading the code; the unit tests register "", "\"\""
and "\"x\"", which read out of bounds without this, but that is only
visible with a memory checker.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c | 15 +++++++--------
 1 file changed, 7 insertions(+), 8 deletions(-)

diff --git a/src/event-parse.c b/src/event-parse.c
index bc6e26a88ec2..d460a205fcc0 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -1231,7 +1231,7 @@ int tep_register_print_string(struct tep_handle *tep, const char *fmt,
 			      unsigned long long addr)
 {
 	struct printk_list *item = malloc(sizeof(*item));
-	char *p;
+	size_t len;
 
 	if (!item)
 		return -1;
@@ -1246,13 +1246,12 @@ int tep_register_print_string(struct tep_handle *tep, const char *fmt,
 	if (!item->printk)
 		goto out_free;
 
-	p = item->printk + strlen(item->printk) - 1;
-	if (*p == '"')
-		*p = 0;
-
-	p -= 2;
-	if (strcmp(p, "\\n") == 0)
-		*p = 0;
+	len = strlen(item->printk);
+	if (len && item->printk[len - 1] == '"') {
+		item->printk[--len] = 0;
+		if (len >= 2 && strcmp(item->printk + len - 2, "\\n") == 0)
+			item->printk[len - 2] = 0;
+	}
 
 	/* The next lookup sorts it into printk_map */
 	tep->printklist = item;
-- 
2.53.0

