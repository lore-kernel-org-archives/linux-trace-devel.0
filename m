Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=lTOz4AHgNFtgXrK5Lwtp2F4OEy6defP8U4S+XAhmXoewsH4h0SMe38Y+Rb+0pVZoTAHl
	 YBmIF2Lt0x+qP/58LOYfC8x2ZU4PXO5aU1PgojXmYsPpBg9KEKm+cKQ08jAJNhp/V0K4X
	 6jlZAMNzKeAGeM/pQkSMtq2/a3esB/15PgwS8FRZkamUzQeXxCly/H7Ou5NX8xdinWqXB
	 Y2XESQQFJ7h3N97c+PARPkP8Ejil4gQE9Ddm7jmRBTzVctcjFPzkD05z4yAnf5IZiBJZR
	 7HOK6eI0QzwV3IpqqNxHfnWscFIxA3f7rFq+49vrhd9EEzgayHY61zaiLLVd0q92Dpw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=jHW1F8XQG/TZJikmOXOk8kab1YjKBlMmbhOL94X1sFU=;
	b=VTpNlNpAPwIImUC2W3M8Gx+gwMXwSo3bhq7thUTjEvQ9EPtoHuVnkUw9gc8QZOEfZfnb
	 q1kEYunQwX763nUKF3SB0osDDZai1crtkMlKgoPDbw2iWuOwywgSDrdjoVJeJXL69iy3R
	 1KxQas0BV0boANT0aaiKsNtTU4/Dv1e56bV/pMlcP1I6qA/NrrAbKpADaCoAEvWYteplB
	 297oO+OF/xQw+eGlAklIRtd+BcXRtX5PnqUnPp1wQbdTuytOBU/82YriJVa+SJqhxhurm
	 SE7M35wDSYyQ6/74dXXpAPdS7C8keXO5gXQm2HcTPKNJy9ey1pm95DMSdtbEgVv1Arw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id BCA68606A6A4
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id AE9541F00AEB;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009htW-02px;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 48/85] libtraceevent: Fix the size of the list made by tep_plugin_list_options()
Date: Thu, 24 Dec 2026 16:30:40 -0500
Message-ID: <20261224213805.2312680-49-rostedt@goodmis.org>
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

tep_plugin_list_options() grows its list of strings with
realloc(list, count + 2), which allocates count + 2 bytes instead of
count + 2 pointers. With more than a couple of options registered, the
strings and the NULL terminator are written past the allocation.

Allocate the size of the pointers. With six options registered, the
unit test aborts with "realloc(): invalid next size" without this.

Fixes: 2687f37d5dd8 ("tools lib traceevent: Add options to plugins")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-plugin.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/src/event-plugin.c b/src/event-plugin.c
index 3b14fd2c02e6..89df336504e2 100644
--- a/src/event-plugin.c
+++ b/src/event-plugin.c
@@ -121,7 +121,7 @@ char **tep_plugin_list_options(void)
 			if (ret < 0)
 				goto err;
 
-			list = realloc(list, count + 2);
+			list = realloc(list, sizeof(*list) * (count + 2));
 			if (!list) {
 				list = temp;
 				free(name);
-- 
2.53.0

