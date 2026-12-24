Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=J3G0z5QH6Kp9T0U6MgZnXPEZ0TKUPcFn0oGGZBiJ2HeuCOLlBfcbG3QAMlKbicBR5hQH
	 eDBfFYC09ry6G3XT78S/MVYaAdi1qXDlsbDJ0BsRquK+drSEpQ2ON7eiLsj0XCmZrMqqJ
	 PCyNWowVzVH0A59EqAsBMt/R0KZksa4/9iWOPGihWLxuA82JDGuyZkQdH0SjLBc9lif5K
	 yT/ApuYS5D7VXTRRh4xxbXVKrCb07VKJzIc/XNd2v05fBdvFQilYjVOF85UlgNXqKWQNW
	 yR2YhmrHZC1u+JFNMoBf92CzE38xwCCM+Id0VswSthr9BlFdIJpmbaAooHPg/WJhbyw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=kmL7Kv6CJSRB+b8EHin2INJap18wffhQG/pAlefNO8s=;
	b=N7WaxtkVEPT69EqgpBf9XuvBYhhd3As7h9mts4jcmEil882+7XY2YC0LYU8vysJEZ6Kp
	 fVqzSBkfy3dxuK1wZDKxGTzfK6xI+uTa6TYieNnAqoL9Xo/af52l4evgrus/5mVq8a4w9
	 AKMNpa4q4Rw6kWXFKt6AltOros/gT+uiYG8XFlbghy1YyN+EgtAw0n5wpPQVZNAzml9Mh
	 Xaqx9k45Mc4xOgEiCsKFDVG32EXJxI1kVKb/9G1CYmMiwyZDjRVySDWrbdq6iQRzNOUyC
	 v9+PYNwxC0AFgUyVo7pIVtYZmrbE2kvE0aXGEaMwCV62Z1TnxI94nEeH0Qw4F1HYnPg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 74F1C606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 6539F1F00AEA;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hsk-37XF;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 38/85] libtraceevent: Fail filters that end in the middle of an expression
Date: Thu, 24 Dec 2026 16:30:30 -0500
Message-ID: <20261224213805.2312680-39-rostedt@goodmis.org>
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

process_filter() checks that the operations and comparisons are
complete when it reaches a ')', but not when it reaches the end of the
filter. A filter that ends before the right side of a comparison or of
a logical operation, like "next_pid ==", is passed on with a NULL
operand to collapse_tree(), where test_arg() dereferences it and
crashes.

Do the same checks at the end of the filter as at a ')', making it a
syntax error. Adding the filter "sched_switch: next_pid ==" in the
unit test crashes without this.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c | 6 ++++++
 1 file changed, 6 insertions(+)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 75d369da0925..3d7411d3cfe7 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1149,6 +1149,12 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 	if (!current_op && !current_exp)
 		goto fail_syntax;
 
+	/* Make sure everything is finished */
+	if (current_exp && !check_op_done(current_exp))
+		goto fail_syntax;
+	if (current_op && !check_op_done(current_op))
+		goto fail_syntax;
+
 	if (!current_op)
 		current_op = current_exp;
 
-- 
2.53.0

