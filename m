Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=4MBQvgYLFL4CTJnerVBxkxp2kt8cTnHRjtTjyuxrmWDVvDcXAIStmM+BC3N9mrf8QMag
	 i0l7x478erSbWh9MwwcsvzGCEHb9aOAqX7E9M8yZRiNR+7HW53Nh3xTPURuGJnJo/h5LK
	 kta7+bES/fK5DRy5bv+MIzLeofaXwgErTxTfRML7xWnVEO1UDWBvKgNpg3g7T+/BoAkET
	 e9AtQ4MsAuRz6mgtX0dNZTuQ6H3AiMXepwtHW0XGR+/rGuOo3l44Q0wntYGsU0ozqwBgY
	 IESMtojpMnGagH8HJPAWcgrrNtqj0Pxj/1eJVSJZAwu8vXuO3nwvXaSl5OvIiWXyTyA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=/vaaHdBUaBr8u4FrCJOIhySQsPq3+VCrbrED0rtW1VQ=;
	b=cMDTm1o5wP3BAB/0l1IiEvjjNDWbKpr7ejxUk2RniFMqIzKDineGTVc2sQYK08A666QN
	 PPUxCENS3gVWYnZIyk4lo2nRMarhD4XqM2FzSmwKrlGIPSkpup4rxoXBBgW8BTRE+5XmD
	 7nMvq0BdqwCMRC+JxVDOVpbWJbdpsngntucIVrXvvYUof1mPhUZssYSWUfGAORUOp39S/
	 5LkbGP76nvaCP/r8vyUK4dOowLGpSuhRgMGxN0jTFB9kkpeEsFKvDGF4YYY1tD9/jROcM
	 ut4IIybvr3cH9bd33P00jJM0xMhJ6cvEy2edprYQNacqa4ARK6qFm4fTHDG2V6nIVEQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2ADBA606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id C18401F00AE8;
	Thu, 24 Dec 2026 21:38:08 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVk-00000009hr9-0b1C;
	Thu, 24 Dec 2026 16:38:08 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 16/85] libtraceevent: Return NULL from tep_get_event() for a negative index
Date: Thu, 24 Dec 2026 16:30:08 -0500
Message-ID: <20261224213805.2312680-17-rostedt@goodmis.org>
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

tep_get_event() is documented to return NULL when the index is out of
range, but it only checks the upper bound. A negative index reads (and
returns) whatever is before the events array.

Check that the index is not negative as well. The unit test for
tep_get_event() with an index of -1 gets a non-NULL pointer without
this.

Fixes: a2b3983c45f7 ("tools lib traceevent: Implement new traceevent APIs for accessing struct tep_handler fields")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-parse-api.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/src/event-parse-api.c b/src/event-parse-api.c
index fd03daf310ea..88bd33542fd8 100644
--- a/src/event-parse-api.c
+++ b/src/event-parse-api.c
@@ -18,7 +18,7 @@
  */
 struct tep_event *tep_get_event(struct tep_handle *tep, int index)
 {
-	if (tep && tep->events && index < tep->nr_events)
+	if (tep && tep->events && index >= 0 && index < tep->nr_events)
 		return tep->events[index];
 
 	return NULL;
-- 
2.53.0

