Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=l+C2g7O3j8u0puM81xLEhmHddKhKq+S/Kuor022kPc/MT94D0gPaIt/YWemhgKx0kubW
	 MJo0J1oOtYqUfZZecCP1WmIa/trp63LYFjxKjlTNEep96utdVdnp62DBdAPV6H+0EQKWs
	 B3NkuF/LUQlm+CQeP0TrpPB3DuRZ3PPb5CtHfDbDwge4pe9m0GPZx11BxJNYBmqLNm7jq
	 bn3/iai0s/te4ejH4lSgeGMbwYN12NmfDVhQBi+0IsmKdu4IIHzjyULNq4Gj2+7Uk2Jk9
	 VGHaZFlDco1fN+lLx2Nzy/40c6t6vO9vz01bfwySQ6gxsoWFW+vIO4RKDmJ5sp8HdJQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=fSbiy3zdGF1UyVL7go47Uxn5Z59zfNbb61dElRnARYA=;
	b=kbRDdG9Q08/cnAEdXIcLiiUmAqkJKpe6yyuoZeHjvmzFSHcOUckuByblU5NaAvmjIaW0
	 0y1qhTnL3leKYBFwHkizzYziNqhoKNmO+yTfHOov0hhnFDOIFqFnMe+jztNFLN0E6AXU9
	 xBApGOU/6Rnq1pAwOsOwpOmLmAggKMwNqFq3dd4es2/Tj0Pyu3VRApeRXwGhOWHJdjV2o
	 HlkdgxCTqd0L+YFe6Cs4ew+gbvcUokjO/kae1JvxWuRFibEWa8AuFyQO1FQJq6CaeGvCC
	 l0158UaU/J+yjPiazZUGRddLRODr5Jh7/dxXmFmhKxIpDTE/qUNDJ3Pzz4TIRL+BVlw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B0DEC606A6A0
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 9DFB71F00AF2;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009htE-3oGX;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 44/85] libtraceevent: Fix trace_seq_vprintf() when the buffer is expanded
Date: Thu, 24 Dec 2026 16:30:36 -0500
Message-ID: <20261224213805.2312680-45-rostedt@goodmis.org>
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

When the output does not fit, trace_seq_vprintf() expands the buffer
and calls vsnprintf() again with the same va_list. But the first
vsnprintf() already consumed it, and using it again is undefined: on
x86_64 the arguments are read from where the first call left off.

Use a copy of the va_list for each vsnprintf() call. In the unit test,
printing a 6000 character string with "[%s]%d" into a new trace_seq
returned and printed the wrong text without this.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/trace-seq.c | 6 +++++-
 1 file changed, 5 insertions(+), 1 deletion(-)

diff --git a/src/trace-seq.c b/src/trace-seq.c
index 8d5ecd2bf877..d4638aed4feb 100644
--- a/src/trace-seq.c
+++ b/src/trace-seq.c
@@ -154,6 +154,7 @@ trace_seq_printf(struct trace_seq *s, const char *fmt, ...)
 int
 trace_seq_vprintf(struct trace_seq *s, const char *fmt, va_list args)
 {
+	va_list ap;
 	int len;
 	int ret;
 
@@ -162,7 +163,10 @@ trace_seq_vprintf(struct trace_seq *s, const char *fmt, va_list args)
 
 	len = (s->buffer_size - 1) - s->len;
 
-	ret = vsnprintf(s->buffer + s->len, len, fmt, args);
+	/* @args may be needed again if the buffer has to be expanded */
+	va_copy(ap, args);
+	ret = vsnprintf(s->buffer + s->len, len, fmt, ap);
+	va_end(ap);
 
 	if (ret >= len) {
 		expand_buffer(s);
-- 
2.53.0

