Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=G8wviCB8si8HYDHihKFKgCuhiO8VzEFyWU1K44tf9y7uAb3s7L0HQz0HKmwB9f/a/XUY
	 dPXeQQ1Zp61DG0F0mAvX2X3SLUd0f7AuqJx0HaQujAULJpKgUVeeZwhMumclGTtj6/fNz
	 9IZ5HPm3hdftla2GPC6wFU5KmHXyRKdXXv4seNamJOr9k3gyPbfU1fE58gvyKyZ/C5h+h
	 EoYNE0L1b52A9JkxW7+mrsfxEYhEJpyergjQM75/V7IQn16egNUXlyjKuq6CqooRxs6NS
	 dvKFpaj+JEZD8DpYbZlYvA4Q+otJky0a18CNUd3P7puwB1t1UIyhxkjwczkdFSCdp2g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=Fg3EN/n8N9zBzbd0oO0uBHQGYhMm3CIDZO9JoYmDlHM=;
	b=fZZO0lt37g9lwngz54sgkywwdBL/G+zl94wih3OOhadhA6Iek/50ezdD0NJSZFItzC5Q
	 5HXuzOf9x41FKgyKpFVP+kDfjjFsyElh/5G8BEbyqB3E+0L412hd8NDMN2XFmWr402Wlt
	 29T1KSU2OpqHbe7+3GVPg/gFyQZnlCnXpogPbRGEFfdpqqBYHD5GV5aP9FNuPfI06wtFn
	 Q4DhU1gaDfPQ+7X2GDVfyR2YYdleNGgKXdNFjcYrJkUrVNn/hIjqoJijC0mw7MeM+zLvT
	 rm57cMaaboPrqgPzlTVkWeoUP0BoLxEgTrcs7MxzylH7zvxxK3Zq9vcNe6ga5WIJPYQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id D3325606A6A9
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id C4CFA1F00AEA;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009htw-0beK;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 53/85] libtraceevent: Document that kbuffer_subbuffer_size() excludes the header
Date: Thu, 24 Dec 2026 16:30:45 -0500
Message-ID: <20261224213805.2312680-54-rostedt@goodmis.org>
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

The man page says kbuffer_subbuffer_size() returns the location, or the
index on the sub-buffer, of the end of the last event. It returns the
sub-buffer's commit value, which counts from the start of the event data,
after the sub-buffer's header (the timestamp and commit fields: 16 bytes
on 64-bit, 12 on 32-bit). For a v7.4 sub-buffer whose last event ends at
byte 2732 of the sub-buffer, it returns 2716.

Callers may already rely on the value, so document what the function
returns instead of changing it.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-kbuffer-create.txt | 10 ++++++----
 1 file changed, 6 insertions(+), 4 deletions(-)

diff --git a/Documentation/libtraceevent-kbuffer-create.txt b/Documentation/libtraceevent-kbuffer-create.txt
index 6f89de914f39..3d8358636d7f 100644
--- a/Documentation/libtraceevent-kbuffer-create.txt
+++ b/Documentation/libtraceevent-kbuffer-create.txt
@@ -76,8 +76,10 @@ into sub buffers. Each sub buffer is as stand alone data segment that has all th
 information to split out the individual events and time stamps. This sub buffer
 is what kbuffer uses to walk the events.
 
-The *kbuffer_subbuffer_size()* returns the location of the end of the last event
-on the sub-buffer. It does not return the size of the sub-buffer itself.
+The *kbuffer_subbuffer_size()* returns the location of the end of the last event,
+counted from the start of the event data: that is, the sub-buffer's commit value.
+It does not include the sub-buffer's header (its timestamp and commit fields) that
+precedes the data, nor is it the size of the sub-buffer itself.
 
 The *kbuffer_refresh()* is to be used if more writes were done on the loaded kbuffer
 where the size of the kbuffer needs to be refreshed to be able to read the new
@@ -100,8 +102,8 @@ The returned descriptor must be freed with *kbuffer_free()*
 
 *kbuffer_load_subbuffer()* returns 0 on success and -1 on error.
 
-*kbuffer_subbuffer_size()* returns the index on the subbuffer where the end
-of the last event is located.
+*kbuffer_subbuffer_size()* returns the offset, from the start of the event data
+(after the sub-buffer's header), where the end of the last event is located.
 
 *kbuffer_start_of_data()* returns the offset of where the data begins on the
 sub-buffer loaded in _kbuf_.
-- 
2.53.0

