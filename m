Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=ewHby0dHqis3rkGIax9xbaGokd6ISeu5ip4UqN7G8KmXOUPvEvqWaBfCQKlqvTX3rwdT
	 9yQYpJnPA2NgbpLFlghRzZ7r50xRJtW0J1tgFgQfDEDeHt8iVKBS/Bml8zYStciAUdeA+
	 AU9Ffe9mFxvXMPNzz6MviuzgGKzuky/yUTp5fKTqqgNN1C6vywV1bKfh10VoV5dpZUnHt
	 3awIInwDe+DLM65EsNLgGcH+YcZKQWstnfEWJmF7Slx80D/6fsirS1imtYTVRAPj9NKbp
	 DwMR+910rbhB6dEAiHujE3sK2sp28ubYrsAh5L73BBTLKP2cnYCJbl2m3Eoip0iN4uQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=zd63RNeLuMbLGsSXTgv7L3938QmMbHsYbZ2QYPLd86c=;
	b=JH5HE5pFStqc46kGVfUwmjI+v+3aZXtchwFPzKyoo0Iank0Rlhv75Nq2QmjJzGR6Rh1G
	 a74ENTa0AWVQieiIOp43H8P1OZ1/r13RWIk/AWgv9d7DOw8S4ZT00R+sELSYkgKU9Xcna
	 gp0kOxWGv8jYO0Gm/6HPQybXS55lNIx2kmoYOrirXErFq7ruEC7qt0WEmIqk5dPBjkaZJ
	 iY0YXg/J8Wr3RaKyX+S7vL8j7nu7AtAFVkpOogCZ4rPx0JaCZqAkmxUAp2L469NE1Fpb8
	 6UVGYAc8Jng5ZhHOMfb4unYc5BNOZ0A4FfaeMnZC8DVlbPDSwr51cdHffY1rhF//8EA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 799A9606A689
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 690091F008B4;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsf-300Y;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 37/85] libtraceevent: Fix double free on filter syntax errors
Date: Thu, 24 Dec 2026 16:30:29 -0500
Message-ID: <20261224213805.2312680-38-rostedt@goodmis.org>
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

When process_filter() fails while it has both a current operation and a
current expression, the expression is part of the operation's tree
(the right side of the operation, or below it): it is added there
before it becomes the current expression. The error path frees both,
which frees the expression twice.

For example, adding the filter "(next_pid == 1 && prev_pid ==)", which
fails on the ')' as the comparison is not finished, aborts with
"free(): double free detected in tcache 2".

Only free the current operation in that case.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c | 3 +++
 1 file changed, 3 insertions(+)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 75b84a0cc4ae..75d369da0925 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1169,6 +1169,9 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 	show_error(event->tep, error_str, "Syntax error");
 	ret = TEP_ERRNO__SYNTAX_ERROR;
  fail:
+	/* When both are set, current_exp is part of the current_op tree */
+	if (current_op)
+		current_exp = NULL;
 	free_arg(current_op);
 	free_arg(current_exp);
 	free_arg(arg);
-- 
2.53.0

