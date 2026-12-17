Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528140;
	b=zv0Lyw6eUj05RgzI8PuymdKxNUjLrUFDC7ivUfRighDPKw4aXOfJFbf0T1K9unHHOPzz
	 5kVVarWFltk56NIHaSCdDp7XBRzbTgHim6quwiuAnhrKg+iD93WH27UVukU2asw1Lq5d0
	 oMsMEdZdhf9+VMLugSw0zVEqbeRlgw/oEdtZqxj2XUtgAoC4QqCpe8JqwJDuSPTlBKUYL
	 dg9rAvxJeXg5G7nmO8meJdskztQIhPeE5O9v8XTF2mFKGFEAEXjv5aEfcRpFgjpPh0SqR
	 R+w3eTQOBpfoEBZ/uHoEezh2U+h/0Smvy9D2MpIY0EjV+pdJt7by0kUtFg5a7+fR5CA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528140;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=uhFzBYuyBC1d1Y/lUiiUBYv0VjhN3OX7f4Koa/Ut3aA=;
	b=R0VuP0x+05bz1ocAnzGyXyUBLGZ++Ad8kZ3T4DNxQh022kNJNgyJDR+1PkohoTFiO6F8
	 N5UIjxG5zPdsxIEjXaj8OXas3PcT99oIhrwwj1laQyNTTSkKz1g8sTU8mGVIMAsRmzHzS
	 /qCG1eetQ1SwRRDPLZ3azwzZe6kFqltu1Ytg4F78kft1VUk57G3x6ICh/0EVW/U6jKRzM
	 G2SKxRDzxylGC32BUoLpWgeC3nYWUIZQm0MZz+ByzXGIZQlvu99bdZ+CRximYP3huUJlO
	 iCqfwfXM9kto8+WZgPc7lZrO88ewSS1UtstaB2DoMYfeT7M0tygMkWZlNbkCCz9e/CA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Pq+bWVIL;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 608C3606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:20 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 608C3606A684
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Pq+bWVIL
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528139;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=uhFzBYuyBC1d1Y/lUiiUBYv0VjhN3OX7f4Koa/Ut3aA=;
	b=Pq+bWVILOpE5G9B26yufLfkn2mB+dJ8+CLzFwOm/buhNMPouXuoy+QEPnGZoE24XNsZ90H
	DiRFkENe4FykYsTRR4Wu+AuwUm5Sv/5aDHuvBMF2DkCOGxLVGxRxaj/beYAzkAW6mIe3ek
	sDJF0CfpQFzCp16OQJI2YhTEhn4ra4Y=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-74-62Fo6X74OJCMJja3kZsR3Q-1; Thu,
 17 Dec 2026 17:22:15 +0000
X-MC-Unique: 62Fo6X74OJCMJja3kZsR3Q-1
X-Mimecast-MFC-AGG-ID: 62Fo6X74OJCMJja3kZsR3Q_1797528134
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 740B1195BDF3;
	Thu, 17 Dec 2026 17:22:14 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 6AEA030000E7;
	Thu, 17 Dec 2026 17:22:13 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 12/40] libtracecmd compress: Don't ignore compress_block error
Date: Thu, 17 Dec 2026 18:21:26 +0100
Message-ID: <20261217172154.749973-13-jmarchan@redhat.com>
In-Reply-To: <20261217172154.749973-1-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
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
X-Scanned-By: MIMEDefang 3.4.1 on 10.30.177.4

In tracecmd_compress_block(), the return value of
handle->proto->compress_block is copied to the unsigned int real_size
variable. The following real_size < 0 is pointless and compression
error are ignored.

Copy the return value to the int ret variable instead, and make sure
the size returned by the compress_block functions never overflow a
signed int.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-compress-zlib.c | 5 +++++
 lib/trace-cmd/trace-compress-zstd.c | 3 ++-
 lib/trace-cmd/trace-compress.c      | 8 ++++----
 3 files changed, 11 insertions(+), 5 deletions(-)

diff --git a/lib/trace-cmd/trace-compress-zlib.c b/lib/trace-cmd/trace-compress-zlib.c
index 413a0764..744a5c10 100644
--- a/lib/trace-cmd/trace-compress-zlib.c
+++ b/lib/trace-cmd/trace-compress-zlib.c
@@ -7,6 +7,7 @@
 #include <dlfcn.h>
 #include <zlib.h>
 #include <errno.h>
+#include <limits.h>
 
 #include "trace-cmd-private.h"
 
@@ -22,6 +23,10 @@ static int zlib_compress(void *ctx, const void *in, int in_bytes, void *out, int
 			(unsigned char *)in, (unsigned long)in_bytes, Z_BEST_COMPRESSION);
 	switch (ret) {
 	case Z_OK:
+		if (obytes > INT_MAX) {
+			errno = -ERANGE;
+			break;
+		}
 		return obytes;
 	case Z_BUF_ERROR:
 		errno = -ENOBUFS;
diff --git a/lib/trace-cmd/trace-compress-zstd.c b/lib/trace-cmd/trace-compress-zstd.c
index 10ae7a4c..0bf56c87 100644
--- a/lib/trace-cmd/trace-compress-zstd.c
+++ b/lib/trace-cmd/trace-compress-zstd.c
@@ -6,6 +6,7 @@
 #include <stdlib.h>
 #include <zstd.h>
 #include <errno.h>
+#include <limits.h>
 
 #include "trace-cmd-private.h"
 
@@ -26,7 +27,7 @@ static int zstd_compress(void *ctx, const void *in, int in_bytes, void *out, int
 		return -1;
 
 	ret = ZSTD_compress2(context->ctx_c, out, out_bytes, in, in_bytes);
-	if (ZSTD_isError(ret))
+	if (ZSTD_isError(ret) || ret > INT_MAX)
 		return -1;
 
 	return ret;
diff --git a/lib/trace-cmd/trace-compress.c b/lib/trace-cmd/trace-compress.c
index 5ed82834..87bc6efc 100644
--- a/lib/trace-cmd/trace-compress.c
+++ b/lib/trace-cmd/trace-compress.c
@@ -332,11 +332,11 @@ int tracecmd_compress_block(struct tracecmd_compression *handle)
 	if (!buf)
 		return -1;
 
-	real_size = handle->proto->compress_block(handle->context, handle->buffer, handle->pointer, buf, size);
-	if (real_size < 0) {
-		ret = real_size;
+	ret = handle->proto->compress_block(handle->context, handle->buffer,
+					    handle->pointer, buf, size);
+	if (ret < 0)
 		goto out;
-	}
+	real_size = ret;
 
 	/* Write compressed data size */
 	endian4 = tep_read_number(handle->tep, &real_size, 4);
-- 
2.56.1

