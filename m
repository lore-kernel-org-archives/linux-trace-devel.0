Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=E4u5XuZ9Fnr19j0IX775tawyTPPB5/pElmNqFZzIxzjg/939fKLmm+BKBFAhxvcyscV+
	 dZonkY+33ImwisDuIbbwpc3U2lPrq8mJ34PJeeEHjMOY+iWelEiA75E5lPTow5Es7aIdP
	 5GQRU825MzYsGbByt2Icmxhgzxp/Hr3wyHHBBX9KtnRuAh12pUKaLH2ibJJ0FtKIvL7m0
	 enMsqfE7hsngtutCiAKCvRWPtWd0CDbwACKZyjelU5Yxt/nYnw5j473B9Vz4I4SvDif7G
	 cLsi1f+rxvkC2AgAh2ZffLOBRBSwatmPSWHHsn2mpVN8WvB9nsapB7p+g1j1RfcJjug==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=BebRJO1CzDvW6G6NC2Z89pXIgfP7og7KAVHL1rwSMJk=;
	b=AiU4LmS4HCtEikQYLXEF1UorpA2eL2gn6mud0EZXuWoUQfoDusUVNrxl+XJgHPnvggc0
	 DJJF4AK1O2HtjiREY3MGLN1KT/ROCyVNwWmJdzGotqX0CCGK5mYEjjjYzwmYU1RdtJGN5
	 OawJ/JTCW+ipucsIylsTDvm3eTb3bcvjDezu0GC+Hy+tNHN+fYt4sNP5cUlIm8yJsx2GI
	 SU7Pg9S1qMi/84Ct6VUXdCCQsGggEfiN8X7z8E8OwNZ3QQ3mMvlIEU7W3QMIWQ8YKIlr3
	 3TnFDlUJsd82iXQgMYvb7nvcR6Y6qAKoFezrLxn0nttRTZzxYoQ9mpvtLVK50WOE7nQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 93FE7606A69D
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 7FD761F00AEB;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009ht0-3Tmj;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 41/85] kbuffer: Fix kbuffer_read_at_offset() for offsets inside a record
Date: Thu, 24 Dec 2026 16:30:33 -0500
Message-ID: <20261224213805.2312680-42-rostedt@goodmis.org>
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

kbuffer_read_at_offset() is documented to return the record that holds
the given offset, which does not need to be the start of the record.
But it moves on while the start of the current record is before the
offset, so any offset after the start of a record returns the record
after it.

Move on only while the end of the current record is not past the
offset. In the unit test, reading at an offset inside a captured
sched_switch event returned the sched_wakeup event that follows it.

Fixes: a51ee4f75cee ("tools lib traceevent: Port kbuffer parser routines")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/kbuffer-parse.c | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)

diff --git a/src/kbuffer-parse.c b/src/kbuffer-parse.c
index f5d3c38d3923..158b222d240e 100644
--- a/src/kbuffer-parse.c
+++ b/src/kbuffer-parse.c
@@ -753,7 +753,8 @@ void *kbuffer_read_at_offset(struct kbuffer *kbuf, int offset,
 	kbuffer_load_subbuffer(kbuf, kbuf->subbuffer);
 	data = kbuffer_read_event(kbuf, ts);
 
-	while (kbuf->curr < offset) {
+	/* Stop at the record that holds @offset */
+	while (data && kbuf->next <= offset) {
 		data = kbuffer_next_event(kbuf, ts);
 		if (!data)
 			break;
-- 
2.53.0

