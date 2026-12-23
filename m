Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.15
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798045628;
	b=0kvUuuDKLHo+B21Y/jFtaE8JmHwjDpusr5STTnHxwZUNNaZPynAQaVkhwl6ZhP1BncS6
	 64g63LvfXQTUapraZRpyepg+Na4BxXvtHjDgemiUj5U5AiXJcpfNJLymHLHP7EHXAqWzk
	 xtVBpOERp3iKvZBFbmxUfTcVkqu6Dr83lKS/ktbFzT05fs4LTgqObl+L84tEgJwLhoiJz
	 z0sIzGm2A0v3UPNXSOPoAXSpJxK484Rl7f3AHlJRur2QtgNuGMNuuJutwzFIZVCK/m4Lm
	 yDMlsmfOBOx2a+7XFQ0eAhajM+akVJCOKBGBcGcJtVt9A6nOijrlLiGIoCoaBcC7S7w==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798045628;
	h=DMARC-Filter:Received:Received:Date:From:To:Subject:Message-ID:
	 X-Mailer:MIME-Version:Content-Type:Content-Transfer-Encoding:
	 X-Rspamd-Server:X-Rspamd-Queue-Id:X-Stat-Signature:X-Spam-Status:
	 X-Session-Marker:X-Session-ID:DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=jG2HGsAf4D7oOvvcIxj/UxupIEvDe7z4jI0T6h9kO7Y=;
	b=TFJbzUL20S888oK4iR+750nL7PVPIxihTVcapyJOZJwKhwGrmPqg/wgBPd9WT6W0wr67
	 bExFeX0Regyo3A5I/qccTdMXcyq4de9oURBWfZ/TLD4Hudyt9mx24ckN4NraxT2KISAvU
	 bKR7pZuMoilEJDmOWgJHbsmZ4VeYQPYNoNQo7CBGEtjm3M8X0ZYllL0AS8RcqddJcn1IP
	 gJue/rPqe+AzCBK45XgLEJ1w6q0bN44vjAX/1KdpYpjoGjUj6lvzhAAX1W4MwfeyN1HKi
	 BcpfQOmkdICkFOjL8FUjyc371rUCXxt0gcvR6T277QyipMcYKqysT72YnL8+pfbh+XQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=RNmwHjpz;
	arc=none smtp.remote-ip=216.40.44.15
Received: from relay.hostedemail.com (smtprelay0015.hostedemail.com [216.40.44.15])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 9766B606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 17:07:07 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 9766B606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=RNmwHjpz
Received: from omf17.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay01.hostedemail.com (Postfix) with ESMTP id A4B571C4266
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 17:07:04 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf17.hostedemail.com (Postfix) with ESMTPA id B84DC19
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 17:07:01 +0000 (UTC)
Date: Wed, 23 Dec 2026 12:06:59 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Linux Trace Devel <linux-trace-devel@vger.kernel.org>
Subject: [PATCH] libtracefs: Update man page on size for the buffer commands
Message-ID: <20261223120659.1ddfa594@gandalf.local.home>
X-Mailer: Claws Mail 3.20.0git84 (GTK+ 2.24.33; x86_64-pc-linux-gnu)
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Type: text/plain; charset=US-ASCII
Content-Transfer-Encoding: 7bit
X-Rspamd-Server: rspamout07
X-Rspamd-Queue-Id: B84DC19
X-Stat-Signature: 5ce311nmsosowm9aoagcwhm4pwx6hd5k
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX18ObZWu8+4+oO3YJLRL3f6Q9I6wLKIoP4g=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:subject:message-id:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=jG2HGsAf4D7oOvvcIxj/UxupIEvDe7z4jI0T6h9kO7Y=; b=RNmwHjpz8GQaQgQ2ONWlexIWS/BctuddHQL7wk2Z7KTQebAofB7qKoa9eEv0gqADcGzFWEL7qwHHRw8HURu7VO0sdocQvMFcNYQCHzS4u1OnFwxudZBMKDIAU569vBXI+dHF7v8vl9/4sphoXkiwqkO6LBLUaIjNcuYLEy8i/dE=
X-HE-Tag: 1798045621-109260
X-HE-Meta: U2FsdGVkX189R2/680DydvxrCNakzQHtL31iOADvAQJqc0ykXSr9/V1n3MIfEI8OkPk4bvAMq/7Lt070Jhlb+EGpTKskgtUcy1YS+emgP6zsZOhHZaJ8U/jiNYuRHby7G0mcy8JGIsd90pGtgDn/BHcabNe/iu+cJUPyWzGYTgpn4oddJE6haAbG4osReNZnq6SuJPG6UExYClbO/zE8qE1hVQXkzx4l8c0UxsJyvtXZNVCQucEl/TpKVU7bRnrp1xJtZX2IU2UWuiQQC/LokuWnHubsnLTs5/a5/Iae3pa6njjeTJqCx8Odk6eD4H0UANAi2dzXS9usFxiGad+LvwdO+SNmoU+DMVnEz60nRYToa5/rQDSNueJO30ZYif1S

From: Steven Rostedt <rostedt@goodmis.org>

The function tracefs_instance_get_buffer_size() returns the size in
kilobytes. Likewise, the function tracefs_instance_set_buffer_size() takes
the size in kilobytes.

This is a rather important aspect of these functions and the man pages
should denote that.

Fixes: 48c026fb ("libtracefs: Add tracefs_instance_set_buffer_size() API")
Fixes: c4efaaf6 ("libtracefs: Add tracefs_instance_get/set_buffer_percent()")
Signed-off-by: Steven Rostedt <rostedt@goodmis.org>
---
 Documentation/libtracefs-instances-utils.txt | 18 ++++++++++--------
 1 file changed, 10 insertions(+), 8 deletions(-)

diff --git a/Documentation/libtracefs-instances-utils.txt b/Documentation/libtracefs-instances-utils.txt
index d2c4f16..2b46196 100644
--- a/Documentation/libtracefs-instances-utils.txt
+++ b/Documentation/libtracefs-instances-utils.txt
@@ -42,14 +42,16 @@ called for the top top instance.
 The *tracefs_instance_exists()* function checks if an instance with the given
 _name_ exists in the system.
 
-The *tracefs_instace_get_buffer_size()* returns the size of the ring buffer. If _cpu_
-is negative, it returns the total size of all the per CPU ring buffers, otherwise
-it returns the size of the per CPU ring buffer for _cpu_.
-
-The *tracefs_instance_set_buffer_size()* function sets the size of the ring buffer.
-If _cpu_ is negative, then it sets all the per CPU ring buffers to _size_ (note
-the total size is the number of CPUs * _size_). If _cpu_ is specified, then it only
-sets the size of the per CPU ring buffer.
+The *tracefs_instace_get_buffer_size()* returns the size in kilobytes of the
+ring buffer. If _cpu_ is negative, it returns the total size of all the per
+CPU ring buffers, otherwise it returns the size of the per CPU ring buffer
+for _cpu_.
+
+The *tracefs_instance_set_buffer_size()* function sets the size of the ring
+buffer.  If _cpu_ is negative, then it sets all the per CPU ring buffers to
+_size_ (in kilobytes) (note the total size is the number of CPUs * _size_).
+If _cpu_ is specified, then it only sets the size of the per CPU ring
+buffer.
 
 The *tracefs_instance_set_buffer_percent()* sets the buffer percent value of
 the tracing ring buffer for _instance_ or the top level buffer if _instance_ is
-- 
2.51.0

