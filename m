Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=mBKPuA0ek+yGk5XdmhJV7YqCDT4eo7XZMOCRenzcrRpReYTh1P0UDfnV15I0HAc2OJNC
	 pu0hnpRh26VkJVavIGaXCodL7sXZl5Zl8dFbaP6vh++fwu0ffCy/nbOkdDDDPzt4eSwmM
	 TePCf1qqebuYeLRRmzCtxIfd0XMUNPG+/jutKkR47Od6ZwLax9LmZ6lMqa12TntE4XnO+
	 ZZvcfhciFQbxWf2HaDXZXB6eGLUcKEEZeA80uVNnpnH3o2Po2CRmAIWn4r78ajANeMj8U
	 je0FyG9JZnaF0QraEYEBH0dlEGxgPEmYE9dghFczbSxpAsknKYW0W0uzZw81/sd1SqQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=Uux1tu7MGGtDWKQeqk5P22Mn0im2YcrBssyS5+QHBsU=;
	b=Z/17jNMvtb9c8+XTZE+DRVlAE7Q3W50lPtB22Ri3YCMg+OFJil4n8qMuyK3SMdiTPLeP
	 tQrCfaCRb9gnFf/xIXQZ1IqtCepB+a+rmqiA2pz9FXYUgLdig3wmE2jcrhdbUFQ4MHOJ6
	 +VgL8y6dS/DI67AWYUPVBU7Hicdk647wDNWFI7ZXH6XurcwuP6GPzY/I68egCKsz+3wAb
	 r+tvS9+ZwD9mY+35bnza7nmTBxkXDsfasC+4SSvDOaYB7XfYS8EUwrZlM2jKnNkZgtvTD
	 zebtSIqjwfgAUoWTMR+Q1gkAidyv+A+fUAipOlfK+BpwAWVY+XdPgLNLe92Eo1Pgm7w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 1CF11606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 0F6231F008B0;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hrk-1eOo;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 25/85] libtraceevent: Fix the offset printed by tep_print_func_field()
Date: Thu, 24 Dec 2026 16:30:17 -0500
Message-ID: <20261224213805.2312680-26-rostedt@goodmis.org>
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

tep_print_func_field() prints the function that holds the address in
the field, followed by the offset of the address in the function. But
it subtracts the address from the start of the function instead of the
other way around, so the offset is negative, and is printed as a huge
unsigned number.

The unit test that prints the ip of a print event 0x41 bytes into a
function gets "marker_func/0xffffffffffffffbf" instead of
"marker_func/0x41".

Fixes: 8de4822b3af0 ("tools lib traceevent: Add pevent_print_func_field() helper function")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/src/event-parse.c b/src/event-parse.c
index 88f36d79f6cc..b216ff0d7590 100644
--- a/src/event-parse.c
+++ b/src/event-parse.c
@@ -8822,7 +8822,7 @@ int tep_print_func_field(struct trace_seq *s, const char *fmt,
 	func = find_func(tep, val);
 
 	if (func)
-		snprintf(tmp, 128, "%s/0x%llx", func->func, func->addr - val);
+		snprintf(tmp, 128, "%s/0x%llx", func->func, val - func->addr);
 	else
 		sprintf(tmp, "0x%08llx", val);
 
-- 
2.53.0

