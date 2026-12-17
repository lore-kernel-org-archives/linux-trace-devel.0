Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528152;
	b=nwf78499WuEGsGrvIvO/uDabPJeauBYAWrd31vU+7WroDJ55flFOH69K1iufZtyvvt6v
	 h50JP/D+9jQRchr0rK9pmYijODnYcq8aY0yi0+4wPpqqeVR9lpwo6XNobGNAHmEb3HDAF
	 UnFgfxx2peq1e73gLQ8UiTdz81dFGC53k1vm/y4K+AcRfwuuT9+chLDY1WlWZFJ2JxbHQ
	 3eZXl/xhNLo662ABhq+ALaAXrLknNy0KbLXt09kI6Pm21MZq5i8lrQ5HnVuPlr7KwBMKs
	 4pyrD7HuHmjd6jTg630gY0NKI7+Akp+8a97RKSw3Bgj7IAk/CZFbB0aUO87Cq2hUIQg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528152;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=2fDpUomgsU8DJZRxficgPhxViFuuiS+CckI+BIT1sRU=;
	b=1I3Epi0d75x0jtBnDMgqEkrgYm0tn5mG5Xvza7w6vIYMGOhe4i3fGs5cwRDks1QGIS+r
	 zPumrlj83hvTqUWhVCwojxSzRD9Jayg71K0cvl77CLLlm35Ye6wlZUAppPiQF+pGZRjqT
	 DcVwnwmN3/8DT71mkEAWaH/SpvJj+rH63/hLChsSu9T1as52I0XtYWtfYHETYdBIuuzDg
	 8w15V/mf17zvvvqpD9/iEbWUp+QlP888wyLVMjH94UWiV6wTGBP/c7Gvd5IDDfGraC5Gf
	 AKy5C5jcJYw8rkDAAe2fh5p+Sag7fhjGIF1VPQj2vr4fMlBKMFGf+UzAl3v/+TAf7rg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b="e/wBr7AM";
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id E58B5606A685
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:29 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org E58B5606A685
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=e/wBr7AM
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528148;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=2fDpUomgsU8DJZRxficgPhxViFuuiS+CckI+BIT1sRU=;
	b=e/wBr7AMUKj1Tqt2ka/qgqyErDAp7llifiVBWwu4NC2vxveZ4+2ZK9BjIEKp3/UoRKyakN
	d7GdQoIChCsgTXs6ZbEOmU1MmqUsE0W9zoyNcjwtNdnXa6BZdNdmGIdj5gUUgBKl78tTRy
	izCDQH8X62tRlEfWstj4cKpz93m80/Y=
Received: from mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-694-pdp8nlVEPW2wCKfySnY5rA-1; Thu,
 17 Dec 2026 17:22:25 +0000
X-MC-Unique: pdp8nlVEPW2wCKfySnY5rA-1
X-Mimecast-MFC-AGG-ID: pdp8nlVEPW2wCKfySnY5rA_1797528144
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 2B4C5195608F;
	Thu, 17 Dec 2026 17:22:24 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 2DFC03001D9A;
	Thu, 17 Dec 2026 17:22:22 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 19/40] libtracemd: Don't free a non-base address in get_trace_req_args()
Date: Thu, 17 Dec 2026 18:21:33 +0100
Message-ID: <20261217172154.749973-20-jmarchan@redhat.com>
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

In get_trace_req_args() the pointer p is used to go through the copy
of a buffer. If an error occurs in the loop, that pointer is freed in
the error path, even though at this point it doesn't point anymore to
the base of the buffer allocated by malloc().

Keep a pointer to the base address and free it in the error path
instead of p.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 13 +++++++------
 1 file changed, 7 insertions(+), 6 deletions(-)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index f8b921e9..1abfbba8 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -1252,7 +1252,7 @@ static int get_trace_req_protos(char *buf, int length,
 static int get_trace_req_args(char *buf, int length, int *argc, char ***argv)
 {
 	unsigned int nr_args;
-	char *p = NULL, *buf_end;
+	char *p = NULL, *args_buf = NULL, *buf_end;
 	char **args = NULL;
 	int ret;
 	int i;
@@ -1272,14 +1272,15 @@ static int get_trace_req_args(char *buf, int length, int *argc, char ***argv)
 		goto out;
 	}
 
-	p = malloc(length);
-	if (!p) {
+	args_buf = malloc(length);
+	if (!args_buf) {
 		ret = -ENOMEM;
 		goto out;
 	}
-	memcpy(p, buf, length);
+	memcpy(args_buf, buf, length);
 
-	buf_end = p + length;
+	p = args_buf;
+	buf_end = args_buf + length;
 	for (i = 0; i < nr_args; i++, p++) {
 		if (p >= buf_end) {
 			ret = -EINVAL;
@@ -1294,7 +1295,7 @@ static int get_trace_req_args(char *buf, int length, int *argc, char ***argv)
 	return 0;
 
 out:
-	free(p);
+	free(args_buf);
 	free(args);
 	return ret;
 
-- 
2.56.1

